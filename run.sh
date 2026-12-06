#!/usr/bin/env bash
set -euo pipefail

# Sega25 one-command launcher: ./run.sh
# Usage: ./run.sh [--port=54444] [--release|--profile|--debug] [other flutter run args]
# Env: CHROME_EXECUTABLE, FLUTTER_BIN override auto-detection.

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

PORT=54444
FLUTTER_ARGS=()

for arg in "$@"; do
  case "$arg" in
    --port=*) PORT="${arg#--port=}";;
    --port) echo "error: --port requires =PORT (e.g. --port=8080)" >&2; exit 1;;
    *) FLUTTER_ARGS+=("$arg");;
  esac
done

if [[ ! -f "$ROOT/pubspec.yaml" ]]; then
  echo "error: no pubspec.yaml in $ROOT — run from project root" >&2
  exit 1
fi

# --- resolve Flutter ---
FLUTTER_BIN="${FLUTTER_BIN:-}"
if [[ -z "$FLUTTER_BIN" ]]; then
  if [[ -x "$HOME/dev/flutter/bin/flutter" ]]; then
    FLUTTER_BIN="$HOME/dev/flutter/bin/flutter"
  elif command -v flutter >/dev/null 2>&1; then
    FLUTTER_BIN="$(command -v flutter)"
  else
    echo "error: flutter not found. Install from https://flutter.dev or set FLUTTER_BIN=/path/to/flutter" >&2
    exit 1
  fi
fi

if [[ ! -x "$FLUTTER_BIN" ]]; then
  echo "error: FLUTTER_BIN=$FLUTTER_BIN not executable" >&2
  exit 1
fi

# --- resolve Chrome ---
if [[ -z "${CHROME_EXECUTABLE:-}" ]]; then
  for cand in "/usr/bin/chromium" "/usr/bin/google-chrome" "/usr/bin/chromium-browser" "/snap/bin/chromium"; do
    if [[ -x "$cand" ]]; then
      export CHROME_EXECUTABLE="$cand"
      break
    fi
  done
  if [[ -z "${CHROME_EXECUTABLE:-}" ]] && command -v chromium >/dev/null 2>&1; then
    export CHROME_EXECUTABLE="$(command -v chromium)"
  elif [[ -z "${CHROME_EXECUTABLE:-}" ]] && command -v google-chrome >/dev/null 2>&1; then
    export CHROME_EXECUTABLE="$(command -v google-chrome)"
  fi
fi

if [[ -z "${CHROME_EXECUTABLE:-}" ]] || [[ ! -x "${CHROME_EXECUTABLE:-}" ]]; then
  echo "error: Chromium/Chrome not found. Install chromium (sudo apt install chromium-browser) or set CHROME_EXECUTABLE=/path/to/chrome" >&2
  exit 1
fi

echo "→ Flutter: $FLUTTER_BIN ($("$FLUTTER_BIN" --version 2>/dev/null | head -n1))"
echo "→ Chrome:  $CHROME_EXECUTABLE"
echo "→ Project: $ROOT"

# Ensure web enabled (idempotent)
"$FLUTTER_BIN" config --enable-web >/dev/null 2>&1 || true

# pub get if needed (cheap check: no .dart_tool or pubspec newer)
if [[ ! -f "$ROOT/.dart_tool/package_config.json" ]] || [[ "$ROOT/pubspec.yaml" -nt "$ROOT/.dart_tool/package_config.json" ]]; then
  echo "→ flutter pub get..."
  "$FLUTTER_BIN" pub get
else
  # still ensure deps are present, but allow fast path
  if ! "$FLUTTER_BIN" pub get --enforce-lockfile >/dev/null 2>&1; then
    "$FLUTTER_BIN" pub get
  fi
fi

# --- free port if occupied (auto mode) ---
free_port() {
  local port="$1"
  local pids=""
  if command -v fuser >/dev/null 2>&1; then
    pids="$(fuser "$port/tcp" 2>/dev/null || true)"
    if [[ -n "$pids" ]]; then
      echo "→ port $port busy (fuser:$pids) — freeing..."
      fuser -k "$port/tcp" 2>/dev/null || true
      sleep 1
    fi
  elif command -v lsof >/dev/null 2>&1; then
    pids="$(lsof -ti tcp:"$port" 2>/dev/null || true)"
    if [[ -n "$pids" ]]; then
      echo "→ port $port busy (pids:$pids) — freeing..."
      # shellcheck disable=SC2086
      kill $pids 2>/dev/null || true
      sleep 1
    fi
  else
    # no tool to probe; try kill old flutter run on that port namespace
    pkill -f "flutter.*--web-port=$port" 2>/dev/null || true
  fi
  # verify freed, else fallback to ephemeral
  if command -v ss >/dev/null 2>&1; then
    if ss -ltn "sport = :$port" 2>/dev/null | grep -q ":$port"; then
      echo "→ port $port still busy — falling back to auto port" >&2
      PORT=0
    fi
  elif command -v lsof >/dev/null 2>&1 && lsof -ti tcp:"$port" >/dev/null 2>&1; then
    echo "→ port $port still busy — falling back to auto port" >&2
    PORT=0
  fi
}

free_port "$PORT"

echo "→ launching on Chrome http://localhost:$PORT (r=hot-reload, R=hot-restart, q=quit) ..."
# shellcheck disable=SC2086
exec "$FLUTTER_BIN" run -d chrome --web-port="$PORT" ${FLUTTER_ARGS[@]+"${FLUTTER_ARGS[@]}"}
