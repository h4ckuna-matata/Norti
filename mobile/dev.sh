#!/usr/bin/env bash
# Run the app in one step. Backend is migrated, started and seeded if needed.
#   ./dev.sh linux                 desktop build
#   ./dev.sh android [serial]      phone (USB or wireless adb) or emulator; starts one if nothing is connected
#   ./dev.sh wifi [serial]         USB phone, then unplug it: API at this laptop's Wi-Fi address
#   ./dev.sh backend               only prepare the local backend
# `android` reaches the backend through `adb reverse`, so Wi-Fi, IPs and firewalls don't matter.
set -euo pipefail

# >------------------------------------------------------------------- Constants
PORT=8000
API="http://localhost:$PORT"
BACKEND_LOG="${TMPDIR:-/tmp}/artapp-backend.log"
IMAGES_DIR="../backend/data/met_paintings"
WAIT_SECONDS=90

cd "$(dirname "$0")"

die() { echo "ERROR: $*" >&2; exit 1; }

# Waits up to WAIT_SECONDS for a command to succeed.
wait_for() {
  local what="$1"; shift
  for ((i = 0; i < WAIT_SECONDS * 2; i++)); do "$@" && return 0; sleep 0.5; done
  die "timed out waiting for $what"
}

find_adb() {
  command -v adb && return
  local sdk
  for sdk in "${ANDROID_HOME:-}" "${ANDROID_SDK_ROOT:-}" "$HOME/Android/Sdk" "$HOME/Library/Android/sdk"; do
    [[ -n "$sdk" && -x "$sdk/platform-tools/adb" ]] && { echo "$sdk/platform-tools/adb"; return; }
  done
  die "adb not found: install Android SDK platform-tools or set ANDROID_HOME"
}

backend_current() { curl -sf -m 2 "$API/openapi.json" | grep -q '"/artworks"'; }
port_free() { ! lsof -ti "tcp:$PORT" -sTCP:LISTEN >/dev/null; }
# This laptop's address on the network its default route uses, e.g. the phone's hotspot.
lan_ip() { ip -4 route get 1.1.1.1 | grep -o 'src [0-9.]*' | cut -d' ' -f2; }

# Migrates the DB, (re)starts an outdated or missing backend with auto-reload, seeds it if empty.
prepare_backend() {
  [[ -d "$IMAGES_DIR" ]] || die "missing $IMAGES_DIR (scraped paintings, not in git): ask the team for it"
  [[ -f ../backend/.env ]] || cp ../backend/.env.example ../backend/.env
  (cd ../backend && uv run alembic upgrade head)
  if ! backend_current; then
    if ! port_free; then
      echo "Stopping outdated backend on port $PORT..."
      lsof -ti "tcp:$PORT" -sTCP:LISTEN | xargs kill
      wait_for "port $PORT to free up" port_free
    fi
    echo "Starting backend, log: $BACKEND_LOG"
    nohup uv run --directory ../backend fastapi dev app/main.py --host 0.0.0.0 --port "$PORT" >"$BACKEND_LOG" 2>&1 </dev/null &
    disown
    backend_current || wait_for "backend (see $BACKEND_LOG)" backend_current
  fi
  uv run --project ../backend python ../scripts/faker.py --images-dir "$IMAGES_DIR"
}

online_devices() { "$adb" devices | awk 'NR > 1 && $2 == "device" { print $1 }'; }

booted() { [[ "$("$adb" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" == 1 ]]; }

start_emulator() {
  local avd="${EMULATOR:-$(flutter emulators | awk -F' • ' '/ • / && $1 !~ /^Id/ { gsub(/ /, "", $1); print $1; exit }')}"
  [[ -n "$avd" ]] || die "no device connected and no emulator configured: plug in a phone or create an AVD"
  echo "Starting emulator $avd..."
  flutter emulators --launch "$avd"
  wait_for "emulator to connect" "$adb" wait-for-device
  wait_for "emulator to boot" booted
}

# Prints the serial to use: the given one, the only connected device, or a freshly started emulator.
pick_device() {
  local wanted="$1" devices
  devices="$(online_devices)"
  if [[ -n "$wanted" ]]; then
    grep -qx "$wanted" <<<"$devices" || die "device $wanted not connected (have: ${devices:-none})"
    echo "$wanted"; return
  fi
  if [[ -z "$devices" ]]; then
    "$adb" devices | grep -q unauthorized && die "phone is connected but unauthorized: accept the USB debugging prompt"
    start_emulator >&2
    devices="$(online_devices)"
  fi
  (( $(wc -l <<<"$devices") == 1 )) || die "several devices connected, pick one: ./dev.sh android <serial>"$'\n'"$devices"
  echo "$devices"
}

# Runs the app on a device; .env is a bundled asset, so the build fails without it even though --dart-define wins.
flutter_run() {
  local device="$1" api="$2"; shift 2
  [[ -f .env ]] || cp .env.example .env
  echo "API: $api"
  flutter run -d "$device" "$@" --dart-define=API_BASE_URL="$api"
}

run_android() {
  adb="$(find_adb)"
  local serial extra=()
  serial="$(pick_device "${1:-}")"
  # Impeller draws a black screen on the emulator's emulated GPU.
  [[ "$serial" == emulator-* ]] && extra=(--no-enable-impeller)
  prepare_backend
  "$adb" -s "$serial" reverse "tcp:$PORT" "tcp:$PORT" >/dev/null
  flutter_run "$serial" "$API" "${extra[@]}"
}

# The phone needs USB (or wireless adb) only for the install; afterwards it talks to the backend over Wi-Fi.
run_wifi() {
  adb="$(find_adb)"
  local serial ip
  [[ -n "$(online_devices)" ]] || die "connect the phone by USB for the install, it can be unplugged afterwards"
  serial="$(pick_device "${1:-}")"
  ip="$(lan_ip)"
  [[ -n "$ip" ]] || die "no network address found: connect this laptop to the phone's network"
  prepare_backend
  flutter_run "$serial" "http://$ip:$PORT"
}

case "${1:-}" in
  linux)         prepare_backend; flutter_run linux "$API" ;;
  android|phone) run_android "${2:-}" ;;
  wifi)          run_wifi "${2:-}" ;;
  backend)       prepare_backend ;;
  *)             echo "usage: ./dev.sh linux | android [serial] | wifi [serial] | backend"; exit 1 ;;
esac
