#!/usr/bin/env sh
set -eu

REPO="${CODE_BETTER_REPO:-awaqawaqawaq/code-better}"
REF="${CODE_BETTER_REF:-main}"
BASE_URL="${CODE_BETTER_BASE_URL:-https://raw.githubusercontent.com/${REPO}/${REF}}"
DOCS_DIR="docs/standards"

FORCE=0
for arg in "$@"; do
  case "$arg" in
    -f|--force) FORCE=1 ;;
    -h|--help)
      cat <<EOF
Usage: init.sh [--force]

Initialize coding standards into the current directory:
  - AGENTS.md
  - ${DOCS_DIR}/comment.md
  - ${DOCS_DIR}/design.md

Options:
  -f, --force   Overwrite existing files

Environment variables:
  CODE_BETTER_REF       Git branch, tag, or commit (default: main)
  CODE_BETTER_REPO      GitHub repo owner/name (default: awaqawaqawaq/code-better)
  CODE_BETTER_BASE_URL  Override base download URL
EOF
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n' "$arg" >&2
      exit 1
      ;;
  esac
done

fetch_file() {
  src="$1"
  dest="$2"

  if [ -e "$dest" ] && [ "$FORCE" -ne 1 ]; then
    printf '  skip   %s (already exists, use --force to overwrite)\n' "$dest"
    return 0
  fi

  dest_dir="$(dirname "$dest")"
  mkdir -p "$dest_dir"

  tmp="${dest}.tmp.$$"
  trap 'rm -f "$tmp"' EXIT INT TERM

  if ! curl -fsSL "${BASE_URL}/${src}" -o "$tmp"; then
    rm -f "$tmp"
    printf '  error  failed to fetch %s\n' "${BASE_URL}/${src}" >&2
    exit 1
  fi

  mv "$tmp" "$dest"
  trap - EXIT INT TERM
  printf '  write  %s\n' "$dest"
}

if ! command -v curl >/dev/null 2>&1; then
  printf 'Error: curl is required.\n' >&2
  exit 1
fi

printf 'Initializing code-better standards (%s@%s)...\n' "$REPO" "$REF"

fetch_file "AGENTS.md" "AGENTS.md"
fetch_file "docs/standards/comment.md" "${DOCS_DIR}/comment.md"
fetch_file "docs/standards/design.md" "${DOCS_DIR}/design.md"

printf 'Done.\n'
