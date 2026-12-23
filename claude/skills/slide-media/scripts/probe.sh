#!/usr/bin/env bash
# Print the first video stream's frame count, frame rate and size, one line per file:
#   frames=N fps=NUM/DEN size=WxH FILE
# Frames are counted by decoding (-count_frames): container headers can omit or misstate the count,
# and frame-exact work needs the real one. This decodes the whole file, so long videos take a while.
set -u
command -v ffprobe >/dev/null || { echo "probe.sh: ffprobe not found; install FFmpeg >= 4.1" >&2; exit 127; }
(( $# )) || { echo "usage: probe.sh FILE..." >&2; exit 2; }

rc=0
for f in "$@"; do
  [[ -f $f ]] || { echo "probe.sh: no such file: $f" >&2; rc=2; continue; }
  w= h= fps= n=
  while IFS='=' read -r k v; do
    case $k in width) w=$v ;; height) h=$v ;; r_frame_rate) fps=$v ;; nb_read_frames) n=$v ;; esac
  done < <(ffprobe -v error -count_frames -select_streams v:0 \
             -show_entries stream=width,height,r_frame_rate,nb_read_frames -of default=nw=1 "$f")
  [[ $n =~ ^[0-9]+$ ]] || { echo "probe.sh: no decodable video stream: $f" >&2; rc=2; continue; }
  echo "frames=$n fps=$fps size=${w}x$h $f"
done
exit $rc
