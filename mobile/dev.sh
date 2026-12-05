#!/usr/bin/env bash
# Run the app in one step.
#   ./dev.sh linux | android        local backend: migrated, started and seeded if needed
#   ./dev.sh wifi                   USB phone, then unplug it: API at this laptop's Wi-Fi address
#   ./dev.sh backend                only prepare the local backend
set -euo pipefail

# >------------------------------------------------------------------- Constants
EMULATOR="Medium_Phone_API_37.0"
ADB="${ANDROID_HOME:-$HOME/Android/Sdk}/platform-tools/adb"
BACKEND_LOG="/tmp/artapp-backend.log"
IMAGES_DIR="../backend/data/met_paintings"

cd "$(dirname "$0")"
target="${1:-}"

adb_serials() { "$ADB" devices | awk 'NR > 1 && $2 == "device" { print $1 }'; }
# This laptop's address on the network its default route uses, e.g. the phone's hotspot.
lan_ip() { ip -4 route get 1.1.1.1 | grep -o 'src [0-9.]*' | cut -d' ' -f2; }

backend_current() { curl -sf -m 2 localhost:8000/openapi.json | grep -q '"/artworks"'; }

# Migrates the DB, (re)starts an outdated or missing backend with auto-reload, seeds it if empty.
prepare_backend() {
  (cd ../backend && uv run alembic upgrade head)
  if ! backend_current; then
    local pid
    pid="$(ss -ltnpH 'sport = :8000' | grep -o 'pid=[0-9]*' | head -1 | cut -d= -f2 || true)"
    if [[ -n "$pid" ]]; then
      echo "Stopping outdated backend (pid $pid)..."
      kill "$pid"
      while ss -ltnH 'sport = :8000' | grep -q .; do sleep 0.5; done
    fi
    echo "Starting backend, log: $BACKEND_LOG"
    nohup uv run --directory ../backend fastapi dev app/main.py --host 0.0.0.0 >"$BACKEND_LOG" 2>&1 </dev/null &
    disown
    until backend_current; do sleep 0.5; done
  fi
  if [[ ! -d "$IMAGES_DIR" ]]; then
    echo "Missing $IMAGES_DIR (scraped paintings, not in git): ask the team for it, then run again."
    exit 1
  fi
  uv run --project ../backend python ../scripts/faker.py --images-dir "$IMAGES_DIR"
}

case "$target" in
  linux)   device="linux";   api="http://localhost:8000"; extra=() ;;
  # Impeller draws a black screen on the emulator's emulated GPU.
  # localhost via adb reverse: works on phones too, and the emulator's own network (10.0.2.2) drops the chat socket.
  android) device=""; api="http://localhost:8000"; extra=(--no-enable-impeller) ;;
  wifi)    device="$(adb_serials | head -1)"; api="http://$(lan_ip):8000"; extra=() ;;
  backend) prepare_backend; exit 0 ;;
  *) echo "usage: ./dev.sh linux|android|wifi | ./dev.sh backend"; exit 1 ;;
esac

if [[ "$target" == wifi ]] && [[ -z "$device" ]]; then
  echo "Connect the phone by USB for the install, it can be unplugged afterwards."
  exit 1
fi

if [[ "$target" == android ]] && [[ -z "$(adb_serials)" ]]; then
  echo "Starting emulator $EMULATOR..."
  flutter emulators --launch "$EMULATOR"
  "$ADB" wait-for-device
  until [[ "$("$ADB" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" == 1 ]]; do sleep 2; done
fi

if [[ "$target" == android ]]; then
  for serial in $(adb_serials); do "$ADB" -s "$serial" reverse tcp:8000 tcp:8000; done
  device="$(adb_serials | head -1)"
fi

prepare_backend
# .env is a bundled asset: the build fails without it, even though --dart-define wins over its value.
[[ -f .env ]] || cp .env.example .env
echo "API: $api"
flutter run -d "$device" "${extra[@]}" --dart-define=API_BASE_URL="$api"
