#!/usr/bin/env bash
# 変更された記事だけをmarkdownlintで自動修正する。
#   引数なし:       未コミットの変更(新規ファイルを含む)が対象
#   引数にコミット: そのコミットからHEADまでの変更が対象(CI用)
set -euo pipefail
cd "$(dirname "$0")/.."

list_files() {
  if [ $# -gt 0 ]; then
    git diff --name-only -z --diff-filter=d "$1" HEAD -- 'content/*.md'
  else
    git diff --name-only -z --diff-filter=d HEAD -- 'content/*.md'
    git ls-files --others --exclude-standard -z -- 'content/*.md'
  fi
}

files=()
while IFS= read -r -d '' file; do
  files+=(":$file") # 先頭の「:」はglobとして解釈させない指定
done < <(list_files "$@")

if [ ${#files[@]} -eq 0 ]; then
  echo "対象の記事はありません"
  exit 0
fi

npx --no-install markdownlint-cli2 --fix "${files[@]}"
