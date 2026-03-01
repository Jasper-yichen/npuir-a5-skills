#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage:
  locate_pass_context.sh --repo <absolute_repo_path> [--target <pass_name_or_file>] [--out <output_file>]

Options:
  --repo    Local repository absolute path (required)
  --target  Pass name or file name (default: TileAndBindSubBlock.cpp)
  --out     Write markdown result to file (optional)
USAGE
}

REPO_PATH=""
TARGET="TileAndBindSubBlock.cpp"
OUT_FILE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo)
      REPO_PATH="${2:-}"
      shift 2
      ;;
    --target)
      TARGET="${2:-}"
      shift 2
      ;;
    --out)
      OUT_FILE="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "[ERROR] Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -z "$REPO_PATH" ]]; then
  echo "[ERROR] --repo is required" >&2
  usage >&2
  exit 1
fi

if [[ ! -d "$REPO_PATH" ]]; then
  echo "[ERROR] repo path does not exist: $REPO_PATH" >&2
  exit 1
fi

if [[ -n "$OUT_FILE" ]]; then
  mkdir -p "$(dirname "$OUT_FILE")"
fi

escape_regex() {
  printf '%s' "$1" | sed -E 's/[][(){}.^$+*?|\\]/\\&/g'
}

normalize_token() {
  printf '%s' "$1" | sed -E 's/\.[^.]+$//' | sed -E 's/([a-z0-9])([A-Z])/\1-\2/g' | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g'
}

TARGET_ESCAPED="$(escape_regex "$TARGET")"
TARGET_TOKEN="$(normalize_token "$TARGET")"
TARGET_TOKEN_REGEX="$(printf '%s' "$TARGET_TOKEN" | sed -E 's/-/[-_]?/g')"

CANDIDATES=()
while IFS= read -r line; do
  [[ -n "$line" ]] && CANDIDATES+=("$line")
done < <(rg --files "$REPO_PATH" | rg -i "(^|/)${TARGET_ESCAPED}$|${TARGET_ESCAPED}|${TARGET_TOKEN_REGEX}" || true)

if [[ ${#CANDIDATES[@]} -eq 0 ]]; then
  REPORT="# Pass Context Locator\n\n## Input\n- repo_path: $REPO_PATH\n- target: $TARGET\n\n## Result\nNo candidate files found."
  if [[ -n "$OUT_FILE" ]]; then
    printf '%b\n' "$REPORT" > "$OUT_FILE"
  else
    printf '%b\n' "$REPORT"
  fi
  exit 0
fi

PRIMARY_FILE="$(printf '%s\n' "${CANDIDATES[@]}" | awk -v t="$TARGET" '
{
  s=0
  if ($0 !~ /\/bishengir\/lib\//) s+=20
  if ($0 ~ /\/test\//) s+=40
  if ($0 !~ /\.cpp$/) s+=10
  n=$0
  sub(/^.*\//, "", n)
  if (n != t) s+=5
  printf "%03d|%s\n", s, $0
}' | sort -t'|' -k1,1n -k2,2 | head -n1 | cut -d'|' -f2-)"

BASE_NAME="$(basename "$PRIMARY_FILE")"
BASE_NOEXT="${BASE_NAME%.*}"
BASE_TOKEN="$(normalize_token "$BASE_NOEXT")"
BASE_TOKEN_REGEX="$(printf '%s' "$BASE_TOKEN" | sed -E 's/-/[-_]?/g')"

SYMBOL_LINES=()
while IFS= read -r line; do
  [[ -n "$line" ]] && SYMBOL_LINES+=("$line")
done < <(rg -n "runOnOperation|attempt|create.*Pass|populate|rewrite|convert|lower|pipeline|fail|degrad" "$PRIMARY_FILE" || true)

PIPELINE_LINES=()
while IFS= read -r line; do
  [[ -n "$line" ]] && PIPELINE_LINES+=("$line")
done < <(rg -n -i "${BASE_NOEXT}|${BASE_TOKEN_REGEX}|enable-[a-z0-9-]*${BASE_TOKEN_REGEX}" \
  "$REPO_PATH/bishengir/lib" "$REPO_PATH/bishengir/include" 2>/dev/null || true)

TEST_LINES=()
while IFS= read -r line; do
  [[ -n "$line" ]] && TEST_LINES+=("$line")
done < <(rg --files "$REPO_PATH/bishengir/test" 2>/dev/null | rg -i "${BASE_NOEXT}|${BASE_TOKEN_REGEX}|${TARGET_TOKEN_REGEX}" || true)

REGISTER_LINES=()
while IFS= read -r line; do
  [[ -n "$line" ]] && REGISTER_LINES+=("$line")
done < <(rg -n -i "${BASE_NOEXT}|${BASE_TOKEN_REGEX}|Passes\\.td|create.*Pass|GEN_PASS" \
  "$REPO_PATH/bishengir/include" "$REPO_PATH/bishengir/lib/CAPI" 2>/dev/null || true)

HELPER_LINES=()
while IFS= read -r line; do
  [[ -n "$line" ]] && HELPER_LINES+=("$line")
done < <(rg --files "$(dirname "$PRIMARY_FILE")" | rg -i "${BASE_TOKEN_REGEX}|helper|pattern" || true)

build_section_lines() {
  local title="$1"
  shift
  local -a lines=("$@")
  echo "## ${title}"
  local has_nonempty=0
  local line
  for line in "${lines[@]}"; do
    if [[ -n "$line" ]]; then
      has_nonempty=1
      break
    fi
  done
  if [[ $has_nonempty -eq 0 ]]; then
    echo "- (none)"
    return
  fi
  local limit=20
  local i=0
  for line in "${lines[@]}"; do
    echo "- ${line}"
    i=$((i + 1))
    if [[ $i -ge $limit ]]; then
      break
    fi
  done
}

REPORT_FILE="$(mktemp)"
{
  echo "# Pass Context Locator"
  echo
  echo "## Input"
  echo "- repo_path: ${REPO_PATH}"
  echo "- target: ${TARGET}"
  echo
  echo "## Candidate Files"
  for c in "${CANDIDATES[@]}"; do
    echo "- ${c}"
  done
  echo
  echo "## Primary File"
  echo "- ${PRIMARY_FILE}"
  echo
  build_section_lines "Primary Symbol Hints (path:line)" "${SYMBOL_LINES[@]-}"
  echo
  build_section_lines "Pipeline/Callsite Hints (path:line)" "${PIPELINE_LINES[@]-}"
  echo
  build_section_lines "Pass Registration Hints (path:line)" "${REGISTER_LINES[@]-}"
  echo
  build_section_lines "Related Tests" "${TEST_LINES[@]-}"
  echo
  build_section_lines "Neighbor Files" "${HELPER_LINES[@]-}"
} > "$REPORT_FILE"

if [[ -n "$OUT_FILE" ]]; then
  cp "$REPORT_FILE" "$OUT_FILE"
else
  cat "$REPORT_FILE"
fi

rm -f "$REPORT_FILE"
