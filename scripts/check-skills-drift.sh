#!/usr/bin/env bash
# Verify .claude/skills/ contents match the hashes pinned in skills-lock.json.
#
# Bash port of check-skills-drift.ps1. v1 shipped only the .ps1, so Linux/macOS
# developers without PowerShell could not run the check locally and CI invoked
# it via `shell: pwsh`. This restores the dual-shell convention (see ADR-0004).
#
# Statuses:
#   DRIFTED  - SKILL.md modified locally; hash no longer matches the lockfile.
#   MISSING  - lockfile entry but no file on disk.
#   UNLOCKED - skill folder on disk but no lockfile entry.
#
# Exit 0 = all match, 1 = any drift.

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"
LOCK="$REPO_ROOT/skills-lock.json"
RED=$'\e[31m'; YELLOW=$'\e[33m'; GREEN=$'\e[32m'; RESET=$'\e[0m'

[[ -f "$LOCK" ]] || { echo "${RED}skills-lock.json missing.${RESET}"; exit 1; }

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{print $1}'
  else shasum -a 256 "$1" | awk '{print $1}'; fi
}

# Parse skills-lock.json -> "name<TAB>hash<TAB>origin" per skill entry.
parse_lock() {
  awk '
    /"skills"[[:space:]]*:[[:space:]]*\{/ { inskills=1; next }
    inskills && match($0, /^[[:space:]]+"[a-zA-Z0-9_-]+"[[:space:]]*:[[:space:]]*\{/) {
      l=$0; sub(/^[[:space:]]+"/, "", l); sub(/".*/, "", l)
      name=l; hash=""; origin=""
    }
    inskills && /"computedHash"[[:space:]]*:/ {
      h=$0; sub(/.*"computedHash"[[:space:]]*:[[:space:]]*"/, "", h); sub(/".*/, "", h); hash=h
    }
    inskills && /"origin"[[:space:]]*:/ {
      o=$0; sub(/.*"origin"[[:space:]]*:[[:space:]]*"/, "", o); sub(/".*/, "", o); origin=o
    }
    inskills && /^[[:space:]]+\}/ && name != "" && hash != "" {
      print name "\t" hash "\t" origin; name=""; hash=""; origin=""
    }
  ' "$LOCK"
}

drift=0
ok=0
locked_names=""

while IFS=$'\t' read -r name hash origin; do
  [[ -z "$name" ]] && continue
  locked_names="$locked_names $name"
  skill_file="$REPO_ROOT/.claude/skills/$name/SKILL.md"
  if [[ ! -f "$skill_file" ]]; then
    printf "  ${RED}MISSING ${RESET} %-32s expected %s\n" "$name" "${hash:0:12}…"
    drift=$((drift + 1))
    continue
  fi
  actual="$(sha256 "$skill_file")"
  if [[ "$actual" != "$hash" ]]; then
    printf "  ${RED}DRIFTED ${RESET} %-32s expected %s  got %s  [%s]\n" \
      "$name" "${hash:0:12}…" "${actual:0:12}…" "${origin:-?}"
    drift=$((drift + 1))
  else
    ok=$((ok + 1))
  fi
done < <(parse_lock)

# Skill folders on disk that are not in the lockfile.
if [[ -d "$REPO_ROOT/.claude/skills" ]]; then
  for d in "$REPO_ROOT/.claude/skills"/*/; do
    [[ -d "$d" ]] || continue
    s="$(basename "$d")"
    if [[ " $locked_names " != *" $s "* ]]; then
      printf "  ${YELLOW}UNLOCKED${RESET} %-32s present on disk, not in skills-lock.json\n" "$s"
      drift=$((drift + 1))
    fi
  done
fi

echo
if (( drift == 0 )); then
  echo "${GREEN}[+] All $ok skills match skills-lock.json${RESET}"
  exit 0
fi
echo "${RED}[!] $drift skill drift issue(s) detected.${RESET}"
echo "    DRIFTED  -> re-fetch from upstream (scripts/sync-skills.sh) or update the lockfile hash."
echo "    MISSING  -> restore the SKILL.md or remove its lockfile entry."
echo "    UNLOCKED -> add the skill to skills-lock.json (origin: template) or remove the folder."
exit 1
