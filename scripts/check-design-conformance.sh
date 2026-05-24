#!/usr/bin/env bash
# Verify all hex colors in frontend code come from the palette defined in
# docs/design/prototype.html :root{} block.
#
# Usage: bash scripts/check-design-conformance.sh [--strict]
#
# Exit codes:
#   0 - conformant
#   1 - violations found
#   2 - docs/design/prototype.html missing (canon not yet set)

set -euo pipefail

STRICT=0
[[ "${1:-}" == "--strict" ]] && STRICT=1

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROTOTYPE="$REPO_ROOT/docs/design/prototype.html"

if [[ ! -f "$PROTOTYPE" ]]; then
  echo "[skip] docs/design/prototype.html not found — design canon not yet set."
  echo "       See docs/design/README.md for how to author it."
  exit 2
fi

# Extract first :root{...} block that actually contains at least one --token
# (a bare :root{} inside a comment must be skipped)
root_block=$(awk '
  BEGIN { in_block=0; has_token=0; buf="" }
  {
    line=$0
    while (length(line) > 0) {
      if (!in_block) {
        # find :root{
        idx = match(line, /:root[[:space:]]*\{/)
        if (idx == 0) break
        line = substr(line, idx + RLENGTH)
        in_block = 1; has_token = 0; buf = ""
      }
      # in_block: scan until }
      cbrace = index(line, "}")
      if (cbrace == 0) {
        buf = buf line "\n"
        if (line ~ /--[a-z0-9-]+[[:space:]]*:/) has_token = 1
        break
      } else {
        chunk = substr(line, 1, cbrace - 1)
        buf = buf chunk
        if (chunk ~ /--[a-z0-9-]+[[:space:]]*:/) has_token = 1
        if (has_token) { print buf; exit }
        # Empty/comment block — keep searching
        line = substr(line, cbrace + 1)
        in_block = 0
      }
    }
  }
' "$PROTOTYPE")

if [[ -z "$root_block" ]]; then
  echo "[fail] prototype.html does not contain a :root{...} block."
  exit 1
fi

# Build palette (lowercase hex set)
declare -A PALETTE
while IFS= read -r line; do
  while [[ "$line" =~ --([a-z0-9-]+)[[:space:]]*:[[:space:]]*(\#[0-9a-fA-F]{3,8}) ]]; do
    hex="${BASH_REMATCH[2],,}"
    name="${BASH_REMATCH[1]}"
    PALETTE["$hex"]="$name"
    # Expand 3-digit hex (#abc -> #aabbcc)
    if [[ ${#hex} -eq 4 ]]; then
      expanded="#${hex:1:1}${hex:1:1}${hex:2:1}${hex:2:1}${hex:3:1}${hex:3:1}"
      PALETTE["$expanded"]="$name"
    fi
    line="${line/${BASH_REMATCH[0]}/}"
  done
done <<< "$root_block"

# Always allow black & white
PALETTE["#000000"]="black"
PALETTE["#fff"]="white"
PALETTE["#ffffff"]="white"

if [[ ${#PALETTE[@]} -le 3 ]]; then
  echo "[fail] :root{} contains no --name:#hex; tokens."
  exit 1
fi

echo "[+] Palette loaded: $((${#PALETTE[@]} - 3)) project tokens"
for hex in "${!PALETTE[@]}"; do
  [[ "$hex" == "#000000" || "$hex" == "#fff" || "$hex" == "#ffffff" ]] && continue
  printf "    --%s = %s\n" "${PALETTE[$hex]}" "$hex"
done | sort
echo

EXTS=("css" "scss" "less" "html" "jsx" "tsx" "vue" "svelte" "astro")
EXCLUDE=(node_modules .git dist build out .next .nuxt docs/design .claude/skills)

# Build find args
find_args=( "$REPO_ROOT" -type f )
for ex in "${EXCLUDE[@]}"; do
  find_args+=( -not -path "*/$ex/*" )
done
find_args+=( \( )
first=1
for ext in "${EXTS[@]}"; do
  if (( first )); then find_args+=( -iname "*.$ext" ); first=0
  else find_args+=( -o -iname "*.$ext" ); fi
done
find_args+=( \) )

violations=0
files_scanned=0
NAMED_RX=':[[:space:]]*(aqua|blue|brown|coral|crimson|cyan|fuchsia|gold|gray|grey|green|indigo|khaki|lime|magenta|maroon|navy|olive|orange|orchid|pink|plum|purple|red|salmon|silver|tan|teal|tomato|violet|yellow)([[:space:]]*[;}!]|[[:space:]]*$)'

while IFS= read -r f; do
  files_scanned=$((files_scanned+1))
  rel="${f#$REPO_ROOT/}"
  line_no=0
  while IFS= read -r line; do
    line_no=$((line_no+1))
    # Find hex colors — extract all matches at once.
    # (v1 mutated $tmp in a loop with ${tmp/$raw/_}; since $raw starts with '#',
    #  bash read the '#' as a start-anchor, the replace never happened, and the
    #  loop spun forever. Extraction avoids the mutate-and-reloop entirely.)
    while IFS= read -r raw; do
      [[ -z "$raw" ]] && continue
      hex="${raw,,}"
      # Keep only valid #RGB / #RRGGBB / #RRGGBBAA (length 4 / 7 / 9 incl. '#').
      [[ ${#hex} -ne 4 && ${#hex} -ne 7 && ${#hex} -ne 9 ]] && continue
      if [[ -z "${PALETTE[$hex]:-}" ]]; then
        if [[ ${#hex} -eq 4 ]]; then
          exp="#${hex:1:1}${hex:1:1}${hex:2:1}${hex:2:1}${hex:3:1}${hex:3:1}"
          [[ -n "${PALETTE[$exp]:-}" ]] && continue
        fi
        snippet=$(echo "$line" | sed 's/^[[:space:]]*//' | cut -c1-80)
        printf "  %s:%d  %s  %s\n" "$rel" "$line_no" "$hex" "$snippet"
        violations=$((violations+1))
      fi
    done < <(grep -oE "#[0-9a-fA-F]{3,8}" <<< "$line" 2>/dev/null)

    # Opaque color functions rgb()/hsl()/hwb()/lab()/lch()/oklch() — almost
    # always a literal color that should be a palette token. Flagged by default.
    if [[ "$line" =~ (^|[^a-zA-Z_-])(rgb|hsl|hwb|lab|lch|oklch|oklab)\([^\)]+\) ]]; then
      snippet=$(echo "$line" | sed 's/^[[:space:]]*//' | cut -c1-80)
      printf "  %s:%d  %s()  %s\n" "$rel" "$line_no" "${BASH_REMATCH[2]}" "$snippet"
      violations=$((violations+1))
    fi
    # Alpha color functions rgba()/hsla() — often legit (overlays/shadows).
    # Named CSS colors used as a value. Both flagged only under --strict.
    if (( STRICT )); then
      if [[ "$line" =~ (rgba|hsla)\([^\)]+\) ]]; then
        snippet=$(echo "$line" | sed 's/^[[:space:]]*//' | cut -c1-80)
        printf "  %s:%d  %s()  %s\n" "$rel" "$line_no" "${BASH_REMATCH[1]}" "$snippet"
        violations=$((violations+1))
      fi
      if [[ "$line" =~ $NAMED_RX ]]; then
        snippet=$(echo "$line" | sed 's/^[[:space:]]*//' | cut -c1-80)
        printf "  %s:%d  named:%s  %s\n" "$rel" "$line_no" "${BASH_REMATCH[1]}" "$snippet"
        violations=$((violations+1))
      fi
    fi
  done < "$f"
done < <(find "${find_args[@]}" 2>/dev/null)

echo
# --- Tailwind / utility-class awareness ------------------------------------
tw_detected=0
if find "$REPO_ROOT" -maxdepth 3 -iname 'tailwind.config.*' -not -path '*/node_modules/*' 2>/dev/null | grep -q .; then
  tw_detected=1
elif grep -rqsE '@tailwind|tailwindcss' "$REPO_ROOT"/*.css "$REPO_ROOT"/package.json 2>/dev/null; then
  tw_detected=1
fi
if (( tw_detected )); then
  echo "[warn] Tailwind detected — KNOWN BLIND SPOT."
  echo "       This check inspects hex / rgb() / hsl() in source. It does NOT see"
  echo "       colors expressed as Tailwind utility classes (e.g. bg-blue-500),"
  echo "       which bypass palette conformance entirely."
  echo "       To close the gap: generate tailwind.config theme.colors FROM the"
  echo "       prototype's :root{} tokens, and lint class names against that theme."
  echo
fi

echo "[i] Scanned $files_scanned files"
echo

if (( violations == 0 )); then
  echo "[+] PASS - all colors conform to the design canon palette."
  exit 0
fi

echo "[!] FAIL - $violations color violation(s) listed above."
echo
echo "How to fix:"
echo "  - Replace each hex with the matching CSS variable from prototype.html, e.g. var(--primary)"
echo "  - If you genuinely need a new color, add it to the :root{} block in docs/design/prototype.html"
echo "    and write an ADR documenting the palette change."
exit 1
