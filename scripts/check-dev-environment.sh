#!/usr/bin/env bash
#
# Read-only dev environment checklist: Cursor agent CLI, Git, Python stack for
# first-app-langgraph WITHOUT needing the repo cloned. Dependency versions are
# embedded in this script.
#
# Dependency resolution: Poetry writes a temp pyproject.toml (embedded catalog), runs
# "poetry check" and "poetry lock --no-interaction" — no pip CLI (needs PyPI network).
#
# Usage:
#   bash check-dev-environment.sh
#   bash check-dev-environment.sh --warn-only
#
# Optional legacy (ignored): --project-path was removed; catalog is always embedded.

set -u
MISSING=()
WARN_ONLY=0

# --- Embedded first-app-langgraph catalog (sync with upstream pyproject.toml / compose when updating) ---
REQUIRES_PYTHON_DESC='>=3.12,<4.0.0'
POETRY_MIN_MAJOR=2
POETRY_CORE_SPEC='poetry-core>=2.0.0,<3.0.0'

# Production deps (PEP 508; embedded in generated pyproject.toml)
PIP_PROD=(
  'langgraph>=1.1.6,<2.0.0'
  'langchain>=1.2.15,<2.0.0'
  'langchain-ollama>=1.1.0,<2.0.0'
  'langgraph-checkpoint-postgres>=3.0.5,<4.0.0'
  'langgraph-checkpoint-sqlite>=3.0.3,<4.0.0'
  'opentelemetry-api>=1.41.0,<2.0.0'
  'opentelemetry-sdk>=1.41.0,<2.0.0'
  'opentelemetry-exporter-otlp-proto-http>=1.41.0,<2.0.0'
  'opentelemetry-instrumentation-fastapi>=0.62b0,<0.63'
  'psycopg[binary]>=3.3.3,<4.0.0'
  'fastapi>=0.136.0,<0.137.0'
  'uvicorn[standard]>=0.44.0,<0.45.0'
  'pydantic>=2.13.1,<3.0.0'
)
PIP_DEV=(
  'pytest>=9.0.3,<10.0.0'
  'pytest-cov>=7.1.0,<8.0.0'
)

# Images from docker-compose.yml (informative; full stack needs Docker)
COMPOSE_IMAGES=(
  'postgres:16-alpine'
  'grafana/tempo:2.7.2'
  'otel/opentelemetry-collector-contrib:0.102.1'
  'grafana/grafana:12.0.0'
)

add_missing() {
  local msg="$1"
  local found=0
  # With `set -u`, an empty MISSING array makes "${MISSING[@]}" error — guard explicitly.
  if [[ ${#MISSING[@]} -gt 0 ]]; then
    for m in "${MISSING[@]}"; do
      if [[ "$m" == "$msg" ]]; then found=1; break; fi
    done
  fi
  if [[ "$found" -eq 0 ]]; then MISSING+=("$msg"); fi
}

# Minimal PEP 621 project matching the reference repo; used only under mktemp + rm -rf.
write_precheck_pyproject() {
  local dir="$1"
  local f="$dir/pyproject.toml"
  {
    echo '[project]'
    echo 'name = "first-app-langgraph-precheck"'
    echo 'version = "0.0.0"'
    echo "requires-python = \"${REQUIRES_PYTHON_DESC}\""
    echo 'dependencies = ['
    local first=1
    for p in "${PIP_PROD[@]}"; do
      local _safe="${p//\"/\\\"}"
      if [[ "$first" -eq 1 ]]; then first=0; else echo ','; fi
      printf '    "%s"' "$_safe"
    done
    echo ''
    echo ']'
    echo ''
    echo '[dependency-groups]'
    echo 'dev = ['
    first=1
    for p in "${PIP_DEV[@]}"; do
      local _safe="${p//\"/\\\"}"
      if [[ "$first" -eq 1 ]]; then first=0; else echo ','; fi
      printf '    "%s"' "$_safe"
    done
    echo ''
    echo ']'
    echo ''
    echo '[build-system]'
    echo "requires = [\"poetry-core>=2.0.0,<3.0.0\"]"
    echo 'build-backend = "poetry.core.masonry.api"'
  } > "$f"
}

first_semver_triple() {
  local s="$1"
  if [[ "$s" =~ ([0-9]+)\.([0-9]+)\.([0-9]+) ]]; then
    echo "${BASH_REMATCH[1]} ${BASH_REMATCH[2]} ${BASH_REMATCH[3]}"
  fi
}

compare_semver() {
  local ia ib ic la lb lc
  read -r ia ib ic <<<"$1"
  read -r la lb lc <<<"$2"
  for tuple in "$ia:$la" "$ib:$lb" "$ic:$lc"; do
    local x="${tuple%%:*}" y="${tuple##*:}"
    if ((10#$x < 10#$y)); then echo -1; return; fi
    if ((10#$x > 10#$y)); then echo 1; return; fi
  done
  echo 0
}

python_ok_for_project() {
  local triple
  triple="$(first_semver_triple "$1")"
  [[ -n "$triple" ]] || return 1
  local maj min
  read -r maj min _ <<<"$triple"
  if (( maj < 3 )); then return 1; fi
  if (( maj == 3 && min < 12 )); then return 1; fi
  if (( maj >= 4 )); then return 1; fi
  return 0
}

poetry_major_ok() {
  local out="$1"
  if [[ "$out" =~ Poetry[[:space:]]*\(version[[:space:]]+([0-9]+) ]]; then
    local pm="${BASH_REMATCH[1]}"
    if ((10#$pm >= POETRY_MIN_MAJOR)); then return 0; fi
  fi
  if [[ "$out" =~ ^([0-9]+)\. ]]; then
    if ((10#${BASH_REMATCH[1]} >= POETRY_MIN_MAJOR)); then return 0; fi
  fi
  return 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-path|-ProjectPath)
      echo "[INFO] --project-path is ignored; dependency catalog is embedded in this script." >&2
      shift 2 ;;
    --warn-only|-WarnOnly)
      WARN_ONLY=1; shift ;;
    -h|--help)
      head -n 22 "$0" | tail -n 16
      exit 0 ;;
    *)
      echo "Unknown arg: $1" >&2
      exit 2 ;;
  esac
done

echo ""
echo "=== Dev environment checklist (read-only) ==="
echo ""

OS="$(uname -s)"
CURSOR_APP_VER_RAW=""
CURSOR_APP_TRIPLE=""
LATEST_RAW=""
LATEST_TRIPLE=""
CURSOR_FOUND=0

if [[ "$OS" == "Darwin" ]]; then
  CURSOR_APP="/Applications/Cursor.app"
  if [[ -d "$CURSOR_APP" ]]; then
    CURSOR_FOUND=1
    if [[ -f "$CURSOR_APP/Contents/Info.plist" ]]; then
      CURSOR_APP_VER_RAW="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$CURSOR_APP/Contents/Info.plist" 2>/dev/null || true)"
    fi
    if [[ -z "$CURSOR_APP_VER_RAW" ]]; then
      CURSOR_APP_VER_RAW="$(mdls -name kMDItemVersion -raw "$CURSOR_APP" 2>/dev/null || true)"
    fi
  fi
  if [[ "$CURSOR_FOUND" -eq 0 ]] && { command -v cursor >/dev/null 2>&1 || command -v cursor-agent >/dev/null 2>&1; }; then
    CURSOR_FOUND=1
  fi
  if command -v brew >/dev/null 2>&1; then
    _bi="$(brew info --cask cursor 2>/dev/null || true)"
    if [[ -n "$_bi" ]]; then
      LATEST_RAW="$(echo "$_bi" | head -1)"
      if [[ "$LATEST_RAW" =~ ([0-9]+\.[0-9]+\.[0-9]+) ]]; then
        LATEST_RAW="${BASH_REMATCH[1]}"
      fi
    fi
  else
    echo "[INFO] Homebrew not found; skipping 'latest Cursor' comparison (install brew or compare manually)"
  fi
elif [[ "$OS" == "Linux" ]]; then
  _candidates=(
    "$HOME/.local/share/cursor/cursor"
    "/usr/share/cursor/cursor"
    "/opt/Cursor/cursor"
  )
  for p in "${_candidates[@]}"; do
    if [[ -x "$p" ]]; then CURSOR_FOUND=1; break; fi
  done
  if [[ "$CURSOR_FOUND" -eq 0 ]]; then
    if command -v cursor >/dev/null 2>&1; then
      _cp="$(command -v cursor)"
      if [[ -x "$_cp" ]]; then CURSOR_FOUND=1; fi
    elif command -v cursor-agent >/dev/null 2>&1; then
      CURSOR_FOUND=1
    fi
  fi
  if command -v apt-cache >/dev/null 2>&1; then
    _ap="$(apt-cache policy cursor 2>/dev/null | sed -n 's/^[[:space:]]*Candidate:[[:space:]]*//p' | head -1)"
    if [[ -n "$_ap" && "$_ap" != "(none)" ]]; then
      LATEST_RAW="$_ap"
    fi
  fi
  if [[ -z "$LATEST_RAW" ]]; then
    echo "[INFO] Could not determine latest Cursor from apt; compare installed version to cursor.com manually"
  fi
else
  echo "[WARN] Unsupported OS for Cursor desktop detection: $OS" >&2
fi

if [[ -n "$CURSOR_APP_VER_RAW" ]]; then
  if [[ "$CURSOR_APP_VER_RAW" =~ ([0-9]+\.[0-9]+\.[0-9]+) ]]; then
    CURSOR_APP_VER_RAW="${BASH_REMATCH[1]}"
  fi
  CURSOR_APP_TRIPLE="$(first_semver_triple "$CURSOR_APP_VER_RAW")"
fi

if [[ "$CURSOR_FOUND" -eq 0 ]]; then
  echo "[WARN] Cursor desktop: not detected (macOS: /Applications/Cursor.app; Linux: common paths / ~/.local/share/cursor)"
  add_missing "Install Cursor 3+ from https://cursor.com and ensure the app is present"
else
  echo "[OK]   Cursor desktop: detected"
  if [[ -n "$CURSOR_APP_TRIPLE" ]]; then
    read -r amaj amin apat <<<"$CURSOR_APP_TRIPLE"
    echo "       Version (detected): ${amaj}.${amin}.${apat}"
    if ((10#$amaj < 3)); then
      echo "[WARN] Cursor major version is ${amaj}; need 3+"
      add_missing "Upgrade Cursor to version 3.x or newer"
    fi
  else
    echo "[WARN] Could not parse Cursor app version"
    add_missing "Verify Cursor version (About); ensure Cursor 3+"
  fi
  if [[ -n "$CURSOR_APP_TRIPLE" && -n "$LATEST_RAW" ]]; then
    LATEST_TRIPLE="$(first_semver_triple "$LATEST_RAW")"
    if [[ -n "$LATEST_TRIPLE" ]]; then
      _cmp="$(compare_semver "$CURSOR_APP_TRIPLE" "$LATEST_TRIPLE")"
      if [[ "$_cmp" == "-1" ]]; then
        echo "[WARN] Installed Cursor may be older than catalog latest ($LATEST_RAW)"
        add_missing "Update Cursor to latest (catalog shows $LATEST_RAW); installed appears $CURSOR_APP_VER_RAW"
      else
        echo "[OK]   Cursor vs catalog latest: OK ($LATEST_RAW)"
      fi
    fi
  fi
fi

echo ""
# Cursor agent CLI: prefer standalone `cursor-agent`, else `cursor agent …` (not plain `cursor --version`).
CURSOR_AGENT_LABEL=""
_cv=""
_ce=1
if command -v cursor-agent >/dev/null 2>&1; then
  CURSOR_AGENT_LABEL="cursor-agent ($(command -v cursor-agent))"
  _cv="$(cursor-agent --version 2>&1)"
  _ce=$?
  if [[ "$_ce" -ne 0 ]]; then
    _cv="$(cursor-agent -v 2>&1)"
    _ce=$?
  fi
elif command -v cursor >/dev/null 2>&1; then
  CURSOR_AGENT_LABEL="cursor agent ($(command -v cursor))"
  _cv="$(cursor agent --version 2>&1)"
  _ce=$?
  if [[ "$_ce" -ne 0 ]]; then
    _cv="$(cursor agent version 2>&1)"
    _ce=$?
  fi
  if [[ "$_ce" -ne 0 ]]; then
    _cv="$(cursor agent --help 2>&1)"
    _ce=$?
  fi
fi

if [[ -z "$CURSOR_AGENT_LABEL" ]]; then
  echo "[WARN] Cursor agent CLI: neither 'cursor-agent' nor 'cursor' on PATH"
  add_missing "Install Cursor agent CLI: ensure 'cursor-agent' or 'cursor' is on PATH (Cursor docs / agent installer)"
else
  echo "       $CURSOR_AGENT_LABEL"
  _cv1="${_cv//$'\n'/ }"
  if [[ -n "$_cv1" ]]; then
    echo "       ${_cv1:0:500}"
    [[ ${#_cv1} -gt 500 ]] && echo "       …"
  fi
  _bad=0
  if [[ "$_ce" -ne 0 ]]; then _bad=1; fi
  if echo "$_cv" | grep -qiE '[Ee]rror:'; then _bad=1; fi
  if [[ "$_bad" -ne 0 ]]; then
    echo "[WARN] Cursor agent CLI: probe failed (tried cursor-agent --version / cursor agent --version / --help)"
    add_missing "Fix Cursor agent CLI: verify 'cursor-agent' or 'cursor agent' runs; reinstall from Cursor"
  else
    echo "[OK]   Cursor agent CLI responds"
    _ct="$(first_semver_triple "$_cv")"
    if [[ -n "$_ct" ]]; then
      read -r cmaj cmin cpat <<<"$_ct"
      if ((10#$cmaj < 3)); then
        add_missing "Cursor agent reports major ${cmaj}; upgrade to Cursor 3 era"
      fi
      if [[ -n "${LATEST_TRIPLE:-}" ]]; then
        if [[ "$(compare_semver "$_ct" "$LATEST_TRIPLE")" == "-1" ]]; then
          add_missing "Cursor agent version older than catalog app ($LATEST_RAW); update Cursor / agent"
        fi
      fi
    fi
  fi
fi

echo ""
if command -v git >/dev/null 2>&1; then
  echo "[OK]   $(git --version 2>&1)"
else
  echo "[WARN] git: not on PATH"
  add_missing "Install Git and ensure it is on PATH"
fi

echo ""
echo "--- Embedded catalog: first-app-langgraph (pre-clone check) ---"
echo "requires-python: $REQUIRES_PYTHON_DESC"
echo "build-system: $POETRY_CORE_SPEC (Poetry PEP 517 backend)"
echo "Poetry CLI: major version >= $POETRY_MIN_MAJOR (for Poetry 2.x / poetry-core 2)"
echo ""
echo "Production dependencies (${#PIP_PROD[@]}):"
for p in "${PIP_PROD[@]}"; do echo "  - $p"; done
echo ""
echo "Dev dependencies (${#PIP_DEV[@]}):"
for p in "${PIP_DEV[@]}"; do echo "  - $p"; done
echo ""
echo "Docker Compose images (full local stack):"
for im in "${COMPOSE_IMAGES[@]}"; do echo "  - $im"; done
echo ""

PY=""
if command -v python3 >/dev/null 2>&1; then PY="python3"; elif command -v python >/dev/null 2>&1; then PY="python"; fi
if [[ -z "$PY" ]]; then
  echo "[WARN] python3/python not on PATH"
  add_missing "Install Python 3.12+ (requires-python $REQUIRES_PYTHON_DESC)"
else
  _pv="$("$PY" --version 2>&1 || true)"
  echo "[OK]   $_pv ($PY)"
  if ! python_ok_for_project "$_pv"; then
    add_missing "Python must satisfy $REQUIRES_PYTHON_DESC (got: $_pv)"
  fi
fi

POETRY_USABLE=0
if ! command -v poetry >/dev/null 2>&1; then
  echo "[WARN] poetry: not on PATH"
  add_missing "Install Poetry $POETRY_MIN_MAJOR.x (https://python-poetry.org/) — project uses poetry-core 2.x"
else
  _pver="$(poetry --version 2>&1 || true)"
  echo "[OK]   $_pver"
  if ! poetry_major_ok "$_pver"; then
    echo "[WARN] Poetry major version should be >= $POETRY_MIN_MAJOR for this project"
    add_missing "Upgrade Poetry to 2.x (matches poetry-core$POETRY_CORE_SPEC in pyproject)"
  else
    POETRY_USABLE=1
  fi
fi

if [[ "$POETRY_USABLE" -eq 1 && -n "$PY" ]]; then
  _td="$(mktemp -d 2>/dev/null || true)"
  if [[ -z "$_td" || ! -d "$_td" ]]; then
    add_missing "mktemp failed; could not run Poetry lock precheck"
  else
    write_precheck_pyproject "$_td"
    echo "[INFO] Poetry: poetry check + poetry lock in temp dir (embedded catalog; needs PyPI network)"
    if ( cd "$_td" && poetry check >/dev/null 2>&1 ); then
      echo "[OK]   poetry check (generated pyproject)"
      _plock="$(cd "$_td" && poetry lock --no-interaction 2>&1)"
      _lr=$?
      if [[ "$_lr" -eq 0 ]]; then
        echo "[OK]   poetry lock: embedded prod + dev dependencies are resolvable"
      else
        echo "[WARN] poetry lock failed"
        echo "$_plock" | head -40
        add_missing "Poetry cannot resolve embedded first-app-langgraph set (see log above; check network/Python $REQUIRES_PYTHON_DESC)"
      fi
    else
      echo "[WARN] poetry check failed on generated pyproject"
      ( cd "$_td" && poetry check 2>&1 | head -25 )
      add_missing "poetry check failed for generated pyproject (see output above)"
    fi
    rm -rf "$_td"
  fi
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "[WARN] docker: not on PATH"
  add_missing "Install Docker for Postgres/Tempo/Grafana stack (embedded compose images listed above)"
else
  if docker version >/dev/null 2>&1; then
    echo "[OK]   docker client responds"
  else
    add_missing "docker is installed but daemon not reachable — start Docker"
  fi
fi
if docker compose version >/dev/null 2>&1; then
  echo "[OK]   $(docker compose version 2>&1 | head -1)"
elif docker-compose version >/dev/null 2>&1; then
  echo "[OK]   $(docker-compose version 2>&1 | head -1)"
else
  echo "[WARN] docker compose not available"
  add_missing "Install Docker Compose (docker compose or docker-compose) for embedded stack images"
fi

# --- Qodo rules (cursor skills) ---
echo ""
QODO_INSTALLED=0
SKILLS_CLI_OK=0
if command -v npx >/dev/null 2>&1; then
  echo "[OK]   npx available"
  _skills_out="$(npx -y skills --version 2>&1)"
  _skills_rc=$?
  if [[ "$_skills_rc" -eq 0 ]] && ! echo "$_skills_out" | grep -qiE 'error|not found|could not'; then
    SKILLS_CLI_OK=1
    echo "[OK]   npx skills CLI responds"
  else
    echo "[WARN] npx skills CLI: probe failed"
    if [[ -n "$_skills_out" ]]; then
      _s1="${_skills_out//$'\n'/ }"
      echo "       ${_s1:0:300}"
      [[ ${#_s1} -gt 300 ]] && echo "       …"
    fi
    add_missing "Install Skills CLI so 'npx skills' works (example: npx -y skills --version)"
  fi
  # Check global install first, then warn if only project-level
  if [[ "$SKILLS_CLI_OK" -eq 1 && -f "$HOME/.agents/.skill-lock.json" ]] && grep -q 'qodo-' "$HOME/.agents/.skill-lock.json" 2>/dev/null; then
    QODO_INSTALLED=1
    echo "[OK]   Qodo skills: installed (global)"
  else
    SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
    PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." 2>/dev/null && pwd || echo "")"
    if [[ "$SKILLS_CLI_OK" -eq 1 && -n "$PROJECT_ROOT" && -f "$PROJECT_ROOT/skills-lock.json" ]] && grep -q 'qodo-' "$PROJECT_ROOT/skills-lock.json" 2>/dev/null; then
      echo "[WARN] Qodo skills: installed at project-level only — must be installed globally"
      add_missing "Install Qodo skills globally: npx skills add -g qodo-ai/qodo-skills/skills/"
    elif [[ "$SKILLS_CLI_OK" -eq 1 ]]; then
      echo "[WARN] Qodo skills: not installed"
      add_missing "Install Qodo skills globally: npx skills add -g qodo-ai/qodo-skills/skills/"
    fi
  fi
else
  echo "[WARN] npx: not on PATH (needed for Qodo rules)"
  add_missing "Install Node.js/npm so 'npx' is available, then run: npx skills add qodo-ai/qodo-skills/skills/"
fi

echo ""
echo "--- MISSING OR NOT LATEST ---"
if [[ ${#MISSING[@]} -eq 0 ]]; then
  echo "(none)"
else
  for m in "${MISSING[@]}"; do echo " * $m"; done
fi
echo ""

if [[ "$WARN_ONLY" -eq 1 ]]; then
  exit 0
fi
if [[ ${#MISSING[@]} -gt 0 ]]; then
  exit 1
fi
exit 0
