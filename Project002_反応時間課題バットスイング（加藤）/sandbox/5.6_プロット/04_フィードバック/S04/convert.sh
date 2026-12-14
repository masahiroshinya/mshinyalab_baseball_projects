#!/bin/bash
# draft.md → docx 変換（sandbox/6.1_Pandoc/技術説明.md の方式）
# 使い方：このフォルダで  bash convert.sh  （出力ファイル名を変えるなら bash convert.sh 出力名.docx）
# 書式は reference.docx（メイリオ・A4・1 枚に収まる余白と文字の大きさ）。作り方は ../技術説明.md
# 文献は 1 枚に収めるため draft.md の末尾に手で短く書いている（[@key] の引用は使っていない）
cd "$(dirname "$0")"
OUT="${1:-フィードバック_S04.docx}"
pandoc draft.md -o "$OUT" -V lang=ja \
  --reference-doc=reference.docx \
  --resource-path=.:figure \
  && echo "出力：$OUT"
