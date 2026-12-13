#!/usr/bin/env bash
set -euo pipefail

DOCS_DIR="docs"
ALLOWED_ROOT=("README.md" "design" "feature" "devops")
ERRORS=0

if [ ! -d "$DOCS_DIR" ]; then
  echo "ERROR: $DOCS_DIR directory not found."
  exit 1
fi

# 1. docs/ 直下に規定外のファイル・ディレクトリがないか検証
for entry in "$DOCS_DIR"/*; do
  [ -e "$entry" ] || continue
  base=$(basename "$entry")
  allowed=false
  for item in "${ALLOWED_ROOT[@]}"; do
    if [ "$base" = "$item" ]; then
      allowed=true
      break
    fi
  done
  if [ "$allowed" = false ]; then
    echo "ERROR: Unauthorized entry in $DOCS_DIR/: $base"
    ERRORS=$((ERRORS + 1))
  fi
done

# 2. 各カテゴリ配下の .md ファイルが親 README.md にリンクされているか検証（孤立ファイル検知）
for cat in design feature devops; do
  cat_dir="$DOCS_DIR/$cat"
  readme="$cat_dir/README.md"

  if [ ! -f "$readme" ]; then
    echo "ERROR: Missing index file: $readme"
    ERRORS=$((ERRORS + 1))
    continue
  fi

  while IFS= read -r -d '' file; do
    rel_path="${file#"$cat_dir/"}"
    if [ "$rel_path" = "README.md" ]; then
      continue
    fi
    if ! grep -Fq "$rel_path" "$readme"; then
      echo "ERROR: Orphaned doc (not linked in $readme): $file"
      ERRORS=$((ERRORS + 1))
    fi
  done < <(find "$cat_dir" -type f -name "*.md" -print0)
done

if [ "$ERRORS" -gt 0 ]; then
  echo "FAILED: $ERRORS documentation structure error(s) found."
  exit 1
fi

echo "OK: docs/ structure and index links are valid."