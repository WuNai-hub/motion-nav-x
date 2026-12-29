#!/bin/bash
# Showcase 发布视频合成（H.264 MP4，高清）
# 用法：把真机/模拟器录制的分段片段放到一个目录，形如：
#   01_list.mp4  02_expand_scene.mp4  03_expand_tabs.mp4 ... 99_end.mp4
# 再为每个片段准备同名 .txt 字幕（可选），然后：
#   ./make_showcase_video.sh <片段目录> [输出文件]
# 依赖：/opt/homebrew/bin/ffmpeg、字体 /System/Library/Fonts/Hiragino Sans GB.ttc
set -euo pipefail

DIR="${1:?用法: make_showcase_video.sh <片段目录> [输出文件]}"
OUT="${2:-showcase_hd.mp4}"
FFMPEG=/opt/homebrew/bin/ffmpeg
WORK="$(mktemp -d /tmp/showcase.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT

shopt -s nullglob
segments=( "$DIR"/*.mp4 )
if [ ${#segments[@]} -eq 0 ]; then echo "没有找到 mp4 片段"; exit 1; fi

list="$WORK/list.txt"; : > "$list"
for seg in "${segments[@]}"; do
  base="${seg%.mp4}"
  cap="$WORK/$(basename "$base").srt"
  {
    echo "1"
    echo "00:00:00,000 --> 00:00:04,000"
    if [ -f "$base.txt" ]; then cat "$base.txt"; else basename "$base"; fi
  } > "$cap"
  # 统一为 1080p25，烧录字幕，重编码保证 concat 一致
  out="$WORK/$(basename "$base").norm.mp4"
  "$FFMPEG" -y -loglevel error -i "$seg" \
    -vf "scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2:color=white,fps=25,subtitles='$cap':force_style='FontName=Hiragino Sans GB,FontSize=18,PrimaryColour=&HFFFFFF&,OutlineColour=&H000000&,Outline=1'" \
    -c:v libx264 -crf 18 -preset medium -pix_fmt yuv420p -an "$out"
  echo "file '$out'" >> "$list"
done

"$FFMPEG" -y -loglevel error -f concat -safe 0 -i "$list" -c copy "$OUT"
echo "已生成: $OUT"
ls -lh "$OUT"
