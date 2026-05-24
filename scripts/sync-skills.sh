#!/usr/bin/env bash
# Sync skills from upstream mattpocock/skills.
#
# Skill content is hash-pinned in skills-lock.json. This is the "dependency
# bump" tool: it fetches the current upstream SKILL.md, shows the diff, and
# (with --apply) adopts it — rewriting the local file and bumping the hash.
#
# v1 documented this workflow but shipped no script (playbook said "sẽ có" /
# "to come"). v2 implements it. See ADR-0004.
#
# Treat every upstream change like a dependency bump — READ THE DIFF first.
#
# Usage:
#   scripts/sync-skills.sh                  # status of all upstream skills
#   scripts/sync-skills.sh <skill>          # show the upstream diff for one skill
#   scripts/sync-skills.sh <skill> --apply  # adopt upstream: rewrite file + bump hash
#
# 'origin: template' skills are maintained in-repo and are never synced.

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"
LOCK="$REPO_ROOT/skills-lock.json"
RAW_BASE="https://raw.githubusercontent.com/mattpocock/skills/main"
RED=$'\e[31m'; YELLOW=$'\e[33m'; GREEN=$'\e[32m'; BOLD=$'\e[1m'; RESET=$'\e[0m'

[[ -f "$LOCK" ]] || { echo "${RED}skills-lock.json missing.${RESET}"; exit 1; }
command -v curl >/dev/null 2>&1 || { echo "${RED}curl is required.${RESET}"; exit 1; }

TARGET="${1:-}"; APPLY=0
[[ "${2:-}" == "--apply" || "${1:-}" == "--apply" ]] && APPLY=1
[[ "$TARGET" == "--apply" ]] && TARGET=""

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{print $1}'
  else shasum -a 256 "$1" | awk '{print $1}'; fi
}

# Parse lockfile -> "name<TAB>origin<TAB>skillPath"
parse_lock() {
  awk '
    /"skills"[[:space:]]*:[[:space:]]*\{/ { inskills=1; next }
    inskills && match($0, /^[[:space:]]+"[a-zA-Z0-9_-]+"[[:space:]]*:[[:space:]]*\{/) {
      l=$0; sub(/^[[:space:]]+"/, "", l); sub(/".*/, "", l)
      name=l; origin=""; path=""
    }
    inskills && /"origin"[[:space:]]*:/ {
      o=$0; sub(/.*"origin"[[:space:]]*:[[:space:]]*"/, "", o); sub(/".*/, "", o); origin=o
    }
    inskills && /"skillPath"[[:space:]]*:/ {
      p=$0; sub(/.*"skillPath"[[:space:]]*:[[:space:]]*"?/, "", p); sub(/"?,?[[:space:]]*$/, "", p); path=p
    }
    inskills && /^[[:space:]]+\}/ && name != "" {
      print name "\t" origin "\t" path; name=""; origin=""; path=""
    }
  ' "$LOCK"
}

update_lock_hash() {  # $1 = skill name, $2 = new hash
  local name="$1" newhash="$2"
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$LOCK" "$name" "$newhash" <<'PY'
import json, sys
lock_path, name, newhash = sys.argv[1], sys.argv[2], sys.argv[3]
with open(lock_path) as f: data = json.load(f)
data["skills"][name]["computedHash"] = newhash
with open(lock_path, "w") as f:
    json.dump(data, f, indent=2); f.write("\n")
print("  lockfile updated for", name)
PY
  else
    echo "  ${YELLOW}python3 not found — update skills-lock.json manually:${RESET}"
    echo "    \"$name\".computedHash = \"$newhash\""
  fi
}

sync_one() {  # $1 name, $2 origin, $3 skillPath
  local name="$1" origin="$2" path="$3"
  local local_file="$REPO_ROOT/.claude/skills/$name/SKILL.md"
  if [[ "$origin" != "mattpocock/skills" ]]; then
    echo "  ${YELLOW}SKIP    ${RESET} $name — origin '$origin' (template-maintained, not synced)"
    return 0
  fi
  local tmp; tmp="$(mktemp)"
  if ! curl -fsSL "$RAW_BASE/$path" -o "$tmp" 2>/dev/null; then
    echo "  ${RED}FETCH-FAIL${RESET} $name — could not fetch $RAW_BASE/$path"
    rm -f "$tmp"; return 1
  fi
  local up_hash local_hash
  up_hash="$(sha256 "$tmp")"
  local_hash="$([[ -f "$local_file" ]] && sha256 "$local_file" || echo "-")"
  if [[ "$up_hash" == "$local_hash" ]]; then
    echo "  ${GREEN}IN-SYNC ${RESET} $name"
    rm -f "$tmp"; return 0
  fi
  echo "  ${YELLOW}CHANGED ${RESET} $name — upstream differs from local"
  if [[ -n "$TARGET" ]]; then
    echo "${BOLD}--- diff: local vs upstream ($name) ---${RESET}"
    diff -u "$local_file" "$tmp" || true
    echo "${BOLD}--- end diff ---${RESET}"
    if (( APPLY )); then
      cp "$tmp" "$local_file"
      update_lock_hash "$name" "$up_hash"
      echo "  ${GREEN}APPLIED ${RESET} $name — local file + lockfile updated."
    else
      echo "  Re-run with --apply to adopt:  scripts/sync-skills.sh $name --apply"
    fi
  fi
  rm -f "$tmp"
  return 0
}

echo "${BOLD}=== sync-skills (upstream: mattpocock/skills) ===${RESET}"
echo
found=0
while IFS=$'\t' read -r name origin path; do
  [[ -z "$name" ]] && continue
  if [[ -n "$TARGET" && "$name" != "$TARGET" ]]; then continue; fi
  found=1
  sync_one "$name" "$origin" "$path"
done < <(parse_lock)

if [[ -n "$TARGET" && $found -eq 0 ]]; then
  echo "${RED}No skill named '$TARGET' in skills-lock.json.${RESET}"
  exit 1
fi
echo
echo "Done. Always read the diff before adopting an upstream change."
