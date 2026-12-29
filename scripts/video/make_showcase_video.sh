#!/bin/bash
# Showcase 发布视频合成（H.264 MP4，高清，烧录字幕）
# 用法：把真机/模拟器录制的分段片段放到一个目录，形如：
#   00_list.mp4  01_expand.mp4  02_island.mp4 ... 10_ink.mp4
# 每段可附带同名 .srt（定时字幕，优先）或 .txt（多行字幕，按时长均分），然后：
#   ./make_showcase_video.sh <片段目录> [输出文件]
# 依赖：/opt/homebrew/bin/ffmpeg、字体 /System/Library/Fonts/Hiragino Sans GB.ttc
#
# 环境变量：SHOWCASE_SIZE（默认 1080:2382，真机 1224x2700 等比）、SHOWCASE_FPS（默认 25）
set -euo pipefail

DIR="${1:?用法: make_showcase_video.sh <片段目录> [输出文件]}"
OUT="${2:-showcase_hd.mp4}"
FFMPEG=/opt/homebrew/bin/ffmpeg
WORK="$(mktemp -d /tmp/showcase.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT

SIZE="${SHOWCASE_SIZE:-1080:2382}"
FPS="${SHOWCASE_FPS:-25}"
FONTSIZE="${SHOWCASE_FONT_SIZE:-20}"

shopt -s nullglob
segments=( "$DIR"/*.mp4 )
if [ ${#segments[@]} -eq 0 ]; then echo "没有找到 mp4 片段"; exit 1; fi

list="$WORK/list.txt"; : > "$list"
for seg in "${segments[@]}"; do
  base="${seg%.mp4}"
  name="$(basename "$base")"
  # 用 ffprobe 取秒数（用于 .txt 字幕均分时长）
  dursec=$(/opt/homebrew/bin/ffprobe -v error -show_entries format=duration -of csv=p=0 "$seg")
  cap="$WORK/$name.srt"
  if [ -f "$base.srt" ]; then
    cp "$base.srt" "$cap"
  elif [ -f "$base.txt" ]; then
    python3 - "$base.txt" "$cap" "$dursec" <<'PY'
import sys
src, dst, dur = sys.argv[1], sys.argv[2], float(sys.argv[3])
lines = [l.rstrip('\n') for l in open(src, encoding='utf-8') if l.strip()]
if not lines:
    lines = [dst.split('/')[-1].replace('.srt','')]
n = len(lines)
step = dur / n
def ts(t):
    ms = int(round(t * 1000))
    h, rem = divmod(ms, 3600000); m, rem = divmod(rem, 60000); s, msec = divmod(rem, 1000)
    return f"{h:02d}:{m:02d}:{s:02d},{msec:03d}"
out = []
for i, line in enumerate(lines):
    a, b = i * step, (i + 1) * step if i < n - 1 else dur
    out.append(f"{i+1}\n{ts(a)} --> {ts(b)}\n{line}\n")
open(dst, 'w', encoding='utf-8').write('\n'.join(out))
PY
  else
    printf '1\n00:00:00,000 --> 00:00:04,000\n%s\n' "$name" > "$cap"
  fi

  out="$WORK/$name.norm.mp4"
  "$FFMPEG" -y -loglevel error -i "$seg" \
    -vf "scale=$SIZE:force_original_aspect_ratio=decrease,pad=$SIZE:(ow-iw)/2:(oh-ih)/2:color=white,fps=$FPS,subtitles='$cap':force_style='FontName=Hiragino Sans GB,FontSize=$FONTSIZE,PrimaryColour=&HFFFFFF&,OutlineColour=&H000000&,Outline=1'" \
    -c:v libx264 -crf 18 -preset medium -pix_fmt yuv420p -an -movflags +faststart "$out"
  echo "file '$out'" >> "$list"
done

"$FFMPEG" -y -loglevel error -f concat -safe 0 -i "$list" -c copy "$OUT"
echo "已生成: $OUT"
ls -lh "$OUT"
