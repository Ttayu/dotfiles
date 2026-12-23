#!/usr/bin/env bash
# Put videos side by side, aligned by source frame index, label each panel with its name and source
# frame number, encode, then check the output with verify.sh (exit status is verify.sh's).
#   stack.sh -o OUT [-f A-B] [-r FPS] [-H HEIGHT] [-l LABEL]... [--crop X,Y,W,H] [--pad]
#            [--lossless] [--font FILE] [--no-labels] [--replace] IN...
# One input gives a labelled cut of that clip. Defaults: all frames of the shortest input, the first
# input's average frame rate, the smallest input height (so no panel is enlarged), labels "dir/file".
set -u
here=${0%/*}
usage() { sed -n '4,5p' "$0" >&2; exit 2; }
die() { echo "stack.sh: $*" >&2; exit 2; }

out= range= fps= height= crop= pad=0 lossless=0 font= labels_on=1 replace=0 labels=()
while (( $# )); do
  case $1 in
    --pad) pad=1 ;; --lossless) lossless=1 ;; --no-labels) labels_on=0 ;; --replace) replace=1 ;;
    -o|-f|-r|-H|-l|--crop|--font)
      (( $# >= 2 )) || usage
      case $1 in
        -o) out=$2 ;; -f) range=$2 ;; -r) fps=$2 ;; -H) height=$2 ;; -l) labels+=("$2") ;;
        --crop) crop=$2 ;; --font) font=$2 ;;
      esac
      shift ;;
    -*) usage ;;
    *) break ;;
  esac
  shift
done
ins=("$@")
(( ${#ins[@]} )) && [[ -n $out ]] || usage
command -v ffmpeg >/dev/null || die "ffmpeg not found; install FFmpeg >= 4.1"
(( ${#labels[@]} == 0 || ${#labels[@]} == ${#ins[@]} )) || die "give one -l per input (${#ins[@]}) or none"
if (( labels_on )) && ! ffmpeg -hide_banner -filters 2>/dev/null | grep -qw drawtext; then
  die "this ffmpeg has no drawtext (built without libfreetype): rerun with --no-labels, label with OpenCV"
fi
[[ ! -e $out ]] || (( replace )) || die "$out exists: pick another name (--replace only if the user asked to redo it)"

# Probe every input: frame counts decide the range, heights the panel size.
min_n= hs=()
for i in "${!ins[@]}"; do
  line=$("$here/probe.sh" "${ins[i]}") || exit 2
  read -r f r s _ <<<"$line"
  n=${f#frames=} hs[i]=${s##*x}
  (( i )) || r0=${r#fps=}
  [[ -n $min_n ]] && (( n >= min_n )) || min_n=$n
done
if [[ -z $fps ]]; then
  # avg_frame_rate (frames / duration), not r_frame_rate: a variable-frame-rate clip (screen or phone
  # recording) can report r_frame_rate 1000/1 or 90000/1, which plays the whole clip in a blink.
  fps=$(ffprobe -v error -select_streams v:0 -show_entries stream=avg_frame_rate -of csv=p=0 "${ins[0]}")
  [[ $fps =~ ^[1-9][0-9]*/[1-9][0-9]*$ ]] || fps=$r0  # 0/0: the container does not tell
  awk -v r="$fps" 'BEGIN { split(r, p, "/"); exit !(p[1] / p[2] > 120) }' &&
    echo "stack.sh: ${ins[0]} plays at $fps (above 120 fps); if that is not its real rate, pass -r FPS" >&2
fi

a=0 b=$((min_n - 1))
if [[ -n $range ]]; then
  [[ $range =~ ^([0-9]+)-([0-9]+)$ ]] || die "-f wants A-B (0-based source frames, inclusive), got $range"
  a=${BASH_REMATCH[1]} b=${BASH_REMATCH[2]}
  if (( b > min_n - 1 )); then
    echo "stack.sh: shortest input has $min_n frames; range clipped to $a-$((min_n - 1))" >&2
    b=$((min_n - 1))
  fi
fi
(( a <= b )) || die "empty range $a-$b (shortest input has $min_n frames)"

# Crop is given as fractions of each frame, so every panel shows the same region even when
# resolutions differ. Cropped panels are enlarged with nearest-neighbour so pixels stay honest.
ch=1 crop_f= flags=
if [[ -n $crop ]]; then
  [[ $crop =~ ^[0-9.]+,[0-9.]+,[0-9.]+,[0-9.]+$ ]] || die "--crop wants X,Y,W,H as fractions 0-1, got $crop"
  IFS=, read -r cx cy cw ch <<<"$crop"
  # ffmpeg would clamp a region that leaves the frame and still report success, so refuse it here.
  awk -v x="$cx" -v y="$cy" -v w="$cw" -v h="$ch" 'BEGIN { exit !(w > 0 && h > 0 && x + w <= 1.000001 && y + h <= 1.000001) }' ||
    die "--crop $crop leaves the frame: need W,H > 0, X+W <= 1 and Y+H <= 1"
  crop_f="crop=w=iw*$cw:h=ih*$ch:x=iw*$cx:y=ih*$cy," flags=":flags=neighbor"
fi
if [[ -z $height ]]; then  # smallest (scale) or tallest (pad) panel height after cropping
  height=$(printf '%s\n' "${hs[@]}" | awk -v c="$ch" -v pad=$pad \
    '{ h = int($1 * c); if (NR == 1 || (pad ? h > m : h < m)) m = h } END { print m }')
fi
# H.264 in yuv420p needs even sizes: round down when scaling, up when padding (pad never shrinks).
if (( pad )); then height=$(( (height + 1) / 2 * 2 )); else height=$(( height / 2 * 2 )); fi

# Put every input on the same 1/FPS timestamp grid (frame k at k/FPS) and encode at -r FPS:
# the encoder then has nothing to drop or duplicate, so panels pair by frame index.
if [[ $fps =~ ^([0-9]+)/([0-9]+)$ ]]; then tb=${BASH_REMATCH[2]}/${BASH_REMATCH[1]}; else tb="1/($fps)"; fi
pix=yuv420p; (( lossless )) && pix=rgb24
fs=$(( height / 20 > 12 ? height / 20 : 12 ))  # ~5% of panel height reads on a projected slide; 12 px floor
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
in_args=() fg= stack_in=
for i in "${!ins[@]}"; do
  f=${ins[i]}; in_args+=(-i "$f")
  if (( pad )); then size_f="pad=w=ceil(iw/2)*2:h=$height:x=(ow-iw)/2:y=(oh-ih)/2"
  else size_f="scale=w=-2:h=$height$flags"; fi
  chain="[$i:v]select='between(n\,$a\,$b)',settb=$tb,setpts=N,$crop_f$size_f,setsar=1"
  if (( labels_on )); then
    d=$(basename "$(dirname "$f")"); [[ $d == . ]] && d= || d+=/
    label=${labels[i]:-$d$(basename "${f%.*}")}
    label=${label//\\/\\\\}; label=${label//%/\\%}  # drawtext expands \ and % in label files
    printf '%s #%%{eif:n+%d:d}' "$label" "$a" >"$tmp/l$i.txt"
    # White on a 60% black box stays readable on any background and still shows what is under it.
    chain+=",drawtext=textfile='$tmp/l$i.txt'${font:+:fontfile='$font'}:fontsize=$fs:fontcolor=white"
    chain+=":box=1:boxcolor=black@0.6:boxborderw=$((fs / 4)):x=$((fs / 2)):y=$((fs / 2))"
  fi
  fg+="$chain,format=$pix[p$i];" stack_in+="[p$i]"
done
if (( ${#ins[@]} > 1 )); then fg+="${stack_in}hstack=inputs=${#ins[@]}:shortest=1[v]"; else fg+="[p0]null[v]"; fi
# Viewing: CRF 18 is visually near-lossless for x264, yuv420p plays in PowerPoint and browsers.
# --lossless: exact RGB for further processing (most players cannot show it).
enc=(-c:v libx264 -crf 18); (( lossless )) && enc=(-c:v libx264rgb -crf 0)
ow=-n; (( replace )) && ow=-y

mkdir -p "$(dirname "$out")"
echo "stack.sh: writing $out: ${#ins[@]} panel(s), source frames $a-$b, fps $fps, height $height" >&2
# -frames:v ends the run after the range; select alone would keep decoding every input to its end.
ffmpeg -hide_banner -loglevel error -nostdin $ow "${in_args[@]}" -filter_complex "$fg" -map '[v]' \
  -frames:v $((b - a + 1)) -r "$fps" "${enc[@]}" -an "$out" || die "ffmpeg failed; filtergraph: $fg"
"$here/verify.sh" "$out" --frames $((b - a + 1)) --fps "$fps"
