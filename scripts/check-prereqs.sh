#!/usr/bin/env bash
# Read-only check of the NEXUS development prerequisites.
# Makes no changes to the system. Exit code: 0 if all required checks pass, 1 otherwise.
set -uo pipefail

RED=$'\033[31m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'; RESET=$'\033[0m'
failures=0

ok()   { printf '%s✔%s %s\n' "$GREEN" "$RESET" "$1"; }
warn() { printf '%s!%s %s\n' "$YELLOW" "$RESET" "$1"; }
fail() { printf '%s✘%s %s\n' "$RED" "$RESET" "$1"; failures=$((failures + 1)); }

# major_version <version-string> -> prints the leading integer
major_version() { printf '%s' "$1" | sed -E 's/^[^0-9]*([0-9]+).*/\1/'; }

# require <name> <command> <min-major> <version-command>
require() {
  local name=$1 cmd=$2 min=$3 vcmd=$4 out major
  if ! command -v "$cmd" >/dev/null 2>&1; then
    fail "$name not found (need >= $min)"
    return
  fi
  out=$(eval "$vcmd" 2>&1 | head -n1)
  major=$(major_version "$out")
  if [[ -n "$major" && "$major" -ge "$min" ]]; then
    ok "$name: $out"
  else
    fail "$name: '$out' (need >= $min)"
  fi
}

echo "== Required tools"
require "Git"     git     2  "git --version | sed 's/git version //'"
require "Node.js" node    20 "node --version"
require "npm"     npm     10 "npm --version"
require "Java"    java    21 "java -version 2>&1 | sed -nE 's/.*version \"([^\"]+)\".*/\1/p'"
require "Maven"   mvn     3  "mvn -v | head -n1 | sed 's/Apache Maven //'"
require "Python"  python3 3  "python3 --version | sed 's/Python //'"
require "Docker"  docker  20 "docker --version | sed 's/Docker version //'"

if python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)' 2>/dev/null; then
  :
else
  fail "Python 3.11+ required"
fi

if docker compose version >/dev/null 2>&1; then
  ok "Docker Compose: $(docker compose version --short 2>/dev/null)"
else
  fail "Docker Compose v2 plugin not available"
fi

echo
echo "== Java toolchain"
java_major=$(major_version "$(java -version 2>&1 | sed -nE 's/.*version "([^"]+)".*/\1/p')")
mvn_java=$(mvn -v 2>/dev/null | sed -nE 's/^Java version: ([^,]+),.*/\1/p')
mvn_major=$(major_version "${mvn_java:-0}")
if [[ "$mvn_major" == "21" ]]; then
  ok "Maven runs on Java $mvn_java"
else
  warn "Maven runs on Java ${mvn_java:-unknown}, but the project targets 21 (java on PATH is $java_major)."
  warn "  Fix: export JAVA_HOME=\"\$(brew --prefix openjdk@21)/libexec/openjdk.jdk/Contents/Home\""
fi

echo
echo "== Docker daemon"
if docker info >/dev/null 2>&1; then
  ok "Docker daemon is running"
else
  fail "Docker daemon is not running — start Docker Desktop"
fi

echo
echo "== Ports (host)"
# Load host ports from .env if present (only the two variables we need; nothing is exported).
pg_port=5433; redis_port=6379
if [[ -f .env ]]; then
  v=$(grep -E '^POSTGRES_HOST_PORT=' .env | tail -n1 | cut -d= -f2); [[ -n "$v" ]] && pg_port=$v
  v=$(grep -E '^REDIS_HOST_PORT='    .env | tail -n1 | cut -d= -f2); [[ -n "$v" ]] && redis_port=$v
fi
check_port() {
  local port=$1 label=$2 holder
  if command -v lsof >/dev/null 2>&1; then
    holder=$(lsof -nP -iTCP:"$port" -sTCP:LISTEN 2>/dev/null | awk 'NR==2 {print $1}')
    if [[ -z "$holder" ]]; then
      ok "Port $port free ($label)"
    elif [[ "$holder" == com.docke* || "$holder" == docker* ]]; then
      ok "Port $port held by Docker ($label — likely already running)"
    else
      warn "Port $port in use by '$holder' — change $label in .env"
    fi
  else
    warn "lsof not available; skipping port check for $port"
  fi
}
check_port "$pg_port"    "POSTGRES_HOST_PORT"
check_port "$redis_port" "REDIS_HOST_PORT"

echo
echo "== Optional tools"
command -v gh >/dev/null 2>&1 && ok "GitHub CLI: $(gh --version | head -n1)" || warn "GitHub CLI (gh) not installed — optional"
[[ -f .env ]] && ok ".env present" || warn ".env missing — run: cp .env.example .env"

echo
if [[ $failures -eq 0 ]]; then
  ok "All required checks passed"
  exit 0
else
  fail "$failures required check(s) failed"
  exit 1
fi
