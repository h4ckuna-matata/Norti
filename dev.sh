#!/usr/bin/env bash
# Run the app in one step (Linux). Backend is migrated, started and seeded if needed.
#   ./dev.sh                       menu: pick how to run and which device
#   ./dev.sh linux                 desktop build
#   ./dev.sh android [serial]      phone (USB or wireless adb) or emulator; without serial: device menu
#   ./dev.sh wifi [serial]         phone on the same network as this laptop (e.g. its hotspot): API at the laptop's IP
#   ./dev.sh backend               only prepare the local backend
# `android` reaches the backend through `adb reverse`, so Wi-Fi, IPs and firewalls don't matter.
# Windows: use dev.ps1 instead.
set -euo pipefail

# >------------------------------------------------------------------- Constants
PORT=8000
API="http://localhost:$PORT"
BACKEND_LOG="${TMPDIR:-/tmp}/artapp-backend.log"
IMAGES_DIR="backend/data/met_paintings"
WAIT_SECONDS=90

cd "$(dirname "$0")"

die() { echo "ERROR: $*" >&2; exit 1; }

# Waits up to WAIT_SECONDS for a command to succeed.
wait_for() {
  local what="$1"; shift
  for ((i = 0; i < WAIT_SECONDS * 2; i++)); do "$@" >/dev/null 2>&1 && return 0; sleep 0.5; done
  die "timed out waiting for $what"
}

require_tools() {
  local tool
  for tool in "$@"; do command -v "$tool" >/dev/null || die "missing '$tool': install it first (see README.md, Uruchomienie)"; done
}

find_adb() {
  command -v adb && return
  local sdk
  for sdk in "${ANDROID_HOME:-}" "${ANDROID_SDK_ROOT:-}" "$HOME/Android/Sdk"; do
    [[ -n "$sdk" && -x "$sdk/platform-tools/adb" ]] && { echo "$sdk/platform-tools/adb"; return; }
  done
  die "adb not found: install Android SDK platform-tools or set ANDROID_HOME"
}

backend_up() { curl -sf -m 2 "$1/openapi.json" | grep -q '"/artworks"'; }
port_free() { ! lsof -ti "tcp:$PORT" -sTCP:LISTEN >/dev/null; }
# This laptop's address on the network its default route uses, e.g. the phone's hotspot.
lan_ip() { ip -4 route get 1.1.1.1 | grep -o 'src [0-9.]*' | cut -d' ' -f2; }

# Seeds fake profiles and artworks if the DB is empty; skipped without the paintings folder (not in git).
seed_backend() {
  if [[ -d "$IMAGES_DIR" ]]; then
    uv run --project backend python scripts/faker.py --images-dir "$IMAGES_DIR"
  else
    echo "WARNING: missing $IMAGES_DIR (scraped paintings, not in git): no demo data, ask the team for it" >&2
  fi
}

# Migrates the DB, (re)starts an outdated or missing backend with auto-reload, seeds it if empty.
prepare_backend() {
  [[ -f backend/.env ]] || cp backend/.env.example backend/.env
  (cd backend && uv run alembic upgrade head)
  if ! backend_up "$API"; then
    if ! port_free; then
      echo "Stopping outdated backend on port $PORT..."
      lsof -ti "tcp:$PORT" -sTCP:LISTEN | xargs kill
      wait_for "port $PORT to free up" port_free
    fi
    echo "Starting backend, log: $BACKEND_LOG"
    nohup uv run --directory backend fastapi dev app/main.py --host 0.0.0.0 --port "$PORT" >"$BACKEND_LOG" 2>&1 </dev/null &
    disown
    backend_up "$API" || wait_for "backend (see $BACKEND_LOG)" backend_up "$API"
  fi
  seed_backend
}

online_devices() { "$adb" devices | awk 'NR > 1 && $2 == "device" { print $1 }'; }

booted() { [[ "$("$adb" -s "$1" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" == 1 ]]; }

running_emulator() { online_devices | grep -m1 '^emulator-'; }

# Prints a numbered menu on stderr and reads the answer from the keyboard. Out: the picked index, from 0.
choose() {
  local title="$1" reply i; shift
  echo >&2; echo "$title" >&2
  for i in $(seq 1 $#); do echo "  $i) ${!i}" >&2; done
  while read -rp "> " reply </dev/tty; do
    [[ "$reply" =~ ^[0-9]+$ ]] && (( reply >= 1 && reply <= $# )) && { echo $((reply - 1)); return; }
    echo "Type a number from 1 to $#." >&2
  done
  die "no choice made"
}

choose_mode() {
  local modes=(wifi android linux backend) idx
  idx="$(choose "How do you want to run the app?" \
    "Phone over Wi-Fi: same network as this computer, e.g. its hotspot" \
    "Phone or emulator through adb: USB cable, wireless adb or emulator" \
    "Linux desktop" \
    "Backend only")"
  echo "${modes[idx]}"
}

connection_of() {
  case "$1" in emulator-*) echo emulator ;; *:* | *._adb-tls-connect._tcp) echo wireless ;; *) echo USB ;; esac
}

list_avds() { flutter emulators 2>/dev/null | awk -F' • ' '/ • / && $1 !~ /^Id/ { gsub(/ /, "", $1); print $1 }'; }

# Out: "kind<TAB>value<TAB>label" per device: connected ones, wireless phones found nearby, and
# emulators to start (when $1 is 1 and none runs).
device_choices() {
  local with_avds="$1" connected serial model name type addr serialno avd
  connected="$("$adb" devices -l | awk 'NR > 1 && $2 == "device" {
    m = $1; for (i = 3; i <= NF; i++) if ($i ~ /^model:/) { m = substr($i, 7); gsub("_", " ", m) }
    print $1 "\t" m }')"
  while IFS=$'\t' read -r serial model; do
    [[ -n "$serial" ]] && printf 'serial\t%s\t%s (%s)\n' "$serial" "$model" "$(connection_of "$serial")"
  done <<<"$connected"
  while read -r name type addr; do
    serialno="${name#adb-}"; serialno="${serialno%-*}"  # mDNS names look like adb-<serialno>-<suffix>
    grep -qF -e "$addr" -e "$serialno" <<<"$connected" && continue
    printf 'mdns\t%s\t%s\n' "$addr" "Wireless phone nearby, $addr (connect)"
  done < <("$adb" mdns services 2>/dev/null | awk 'NR > 1 && ($2 == "_adb._tcp" || $2 == "_adb-tls-connect._tcp")')
  if [[ "$with_avds" == 1 ]] && ! grep -q '^emulator-' <<<"$connected"; then
    while read -r avd; do printf 'avd\t%s\t%s\n' "$avd" "Emulator $avd (start)"; done < <(list_avds)
  fi
}

connect_wireless() {
  echo "Connecting to $1..." >&2
  "$adb" connect "$1" >&2 || true
  for _ in $(seq 10); do online_devices | grep -qx "$1" && return 0; sleep 0.5; done
  echo "Could not connect to $1: is Wireless debugging on? Try pairing it first." >&2
  return 1
}

pair_phone() {
  local addr code
  echo >&2
  echo "On the phone (same Wi-Fi as this computer): Settings > Developer options > Wireless debugging" >&2
  echo "> Pair device with pairing code." >&2
  read -rp "IP address & Port shown there, e.g. 192.168.1.5:37145: " addr </dev/tty
  read -rp "Wi-Fi pairing code: " code </dev/tty
  if "$adb" pair "$addr" "$code" >&2; then
    echo "Paired. The phone connects by itself in a few seconds; pick it below (or Refresh)." >&2
    sleep 3
  else
    echo "Pairing failed: check the address and code, they change each time the dialog opens." >&2
  fi
}

start_emulator() {
  local serial
  echo "Starting emulator $1..." >&2
  flutter emulators --launch "$1" >&2
  wait_for "emulator to connect" running_emulator
  serial="$(running_emulator)"
  wait_for "emulator to boot" booted "$serial"
  echo "$serial"
}

# In: a serial from the command line (may be empty), 1 to offer emulators. Out: the serial of a ready device.
# Without a serial it asks, unless exactly one device is connected and nothing else is around.
pick_device() {
  local wanted="$1" with_avds="$2" choices labels idx kind value label
  if [[ -n "$wanted" ]]; then
    online_devices | grep -qx "$wanted" || connect_wireless "$wanted" || die "device $wanted not connected"
    echo "$wanted"; return
  fi
  while true; do
    mapfile -t choices < <(device_choices "$with_avds")
    if (( ${#choices[@]} == 1 )) && [[ "${choices[0]}" == serial* ]]; then
      IFS=$'\t' read -r kind value label <<<"${choices[0]}"
      echo "Using $label" >&2; echo "$value"; return
    fi
    [[ -t 0 ]] || die "pick a device: ./dev.sh $MODE <serial>"$'\n'"$(online_devices)"
    "$adb" devices | grep -q unauthorized && echo "A phone is connected but unauthorized: accept the prompt on it, then Refresh." >&2
    labels=()
    for idx in "${!choices[@]}"; do labels+=("$(cut -f3 <<<"${choices[idx]}")"); done
    labels+=("Pair a new wireless phone" "Refresh the list")
    idx="$(choose "Which device?" "${labels[@]}")"
    if (( idx == ${#choices[@]} )); then pair_phone; continue; fi
    (( idx > ${#choices[@]} )) && continue
    IFS=$'\t' read -r kind value label <<<"${choices[idx]}"
    case "$kind" in
      serial) echo "$value"; return ;;
      mdns)   connect_wireless "$value" && { echo "$value"; return; } ;;
      avd)    start_emulator "$value"; return ;;
    esac
  done
}

# Generates *.g.dart and *.freezed.dart (not in git), then runs the app.
# .env is a bundled asset, so the build fails without it even though --dart-define wins.
flutter_run() {
  local device="$1" api="$2"; shift 2
  cd mobile
  [[ -f .env ]] || cp .env.example .env
  flutter pub get
  dart run build_runner build
  echo "API: $api"
  flutter run -d "$device" "$@" --dart-define=API_BASE_URL="$api"
}

run_linux() {
  pkg-config --exists libsecret-1 2>/dev/null \
    || die "missing libsecret (needed by flutter_secure_storage): sudo dnf install libsecret-devel  # Ubuntu: sudo apt install libsecret-1-dev"
  prepare_backend
  flutter_run linux "$API"
}

run_android() {
  adb="$(find_adb)"
  local serial extra=()
  serial="$(pick_device "${1:-}" 1)"
  # Impeller draws a black screen on the emulator's emulated GPU.
  [[ "$serial" == emulator-* ]] && extra=(--no-enable-impeller)
  prepare_backend
  "$adb" -s "$serial" reverse "tcp:$PORT" "tcp:$PORT" >/dev/null
  flutter_run "$serial" "$API" "${extra[@]}"
}

# adb (USB or wireless) is needed only for the install; afterwards the app talks to the backend over Wi-Fi.
run_wifi() {
  adb="$(find_adb)"
  local serial ip
  serial="$(pick_device "${1:-}" 0)"
  ip="$(lan_ip)"
  [[ -n "$ip" ]] || die "no network address found: connect this laptop to the phone's network"
  prepare_backend
  # Checked from the phone: the laptop reaching its own IP would bypass the firewall.
  "$adb" -s "$serial" shell "toybox nc -w 3 $ip $PORT </dev/null" >/dev/null 2>&1 \
    || die "phone can't reach http://$ip:$PORT: same network? firewall? e.g. sudo firewall-cmd --add-port=$PORT/tcp"
  "$adb" -s "$serial" reverse --remove "tcp:$PORT" 2>/dev/null || true
  flutter_run "$serial" "http://$ip:$PORT"
}

require_tools uv flutter dart curl lsof
MODE="${1:-}"
[[ -z "$MODE" && -t 0 ]] && MODE="$(choose_mode)"
case "$MODE" in
  linux)         run_linux ;;
  android|phone) run_android "${2:-}" ;;
  wifi)          run_wifi "${2:-}" ;;
  backend)       prepare_backend ;;
  *)             echo "usage: ./dev.sh [linux | android [serial] | wifi [serial] | backend]"; exit 1 ;;
esac
