#!/usr/bin/env zsh
# Behavior: claude/skills/slide-media/scripts (probe.sh, verify.sh, stack.sh) on synthetic clips whose
# frame k has luma 4k, so a pixel tells which source frame a panel shows. Needs FFmpeg >= 4.1 with
# drawtext (FFmpeg >= 5.1 to build v); a: 320x240 @ 30 fps, 60 frames; b: 640x360 @ 16 fps, 40 frames;
# c: 30000/1001 fps, 10 frames; v: variable rate, 30 frames 40-68 ms apart (r_frame_rate 2000/1,
# avg_frame_rate 30000/1193); h: 240 fps, 10 frames.
#
# | case                 | command                                       | expect                                 |
# |----------------------|-----------------------------------------------|----------------------------------------|
# | probe                | probe.sh a b                                  | frames, exact fps and size per file    |
# | probe missing        | probe.sh nope.mp4                             | exit 2                                 |
# | verify match         | verify.sh a --frames 60 --fps 30 --size ..    | exit 0                                 |
# | verify rounded fps   | verify.sh c --fps 29.97                       | exit 0 (within 0.005)                  |
# | verify mismatch      | verify.sh a --frames 59 --fps 16              | exit 1, one FAIL line per field        |
# | stack heights+fps    | stack.sh a b                                  | 40 frames, a's fps, 320+426 x 240      |
# | stack aligns index   | stack.sh -f 10-29 a b, output frame 5         | both show frame 15 (by time: b's 8)    |
# | stack range clipped  | stack.sh -f 30-50 -r 30000/1001 a b           | 10 frames (b ends at 39), 30000/1001   |
# | stack pad            | stack.sh --pad a b                            | no scaling: 320+640 x 360              |
# | stack crop           | stack.sh --crop .25,.25,.5,.5 -H 480 a b      | same region enlarged: 640+854 x 480    |
# | stack crop outside   | stack.sh --crop .5,.5,.9,.9 a                 | exit 2, no output file                 |
# | stack label escaping | stack.sh -l 'x: 100%' -l 'y\z' a b            | exit 0                                 |
# | stack no overwrite   | stack.sh -o existing                          | exit 2, file unchanged                 |
# | stack vfr rate       | stack.sh v                                    | 30 frames at avg rate 30000/1193       |
# | stack fast rate warn | stack.sh h                                    | one "above 120" line on stderr         |
source ${${(%):-%x}:A:h:h}/zsh/lib.zsh
S=$SBX_REPO/claude/skills/slide-media/scripts
tmp=$(mktemp -d)
cd $tmp
clip() {  # clip NAME SIZE RATE FRAMES [ARGS...]: frame k is flat grey with luma 4k (lossless)
  ffmpeg -v error -f lavfi -i "color=size=${2}:rate=${3},geq=lum=4*N:cb=128:cr=128" -frames:v $4 \
    "${@[5,-1]}" -c:v libx264 -qp 0 -pix_fmt yuv420p $1.mp4
}
clip a 320x240 30 60; clip b 640x360 16 40; clip c 320x240 30000/1001 10; clip h 320x240 240 10
clip v 320x240 30 30 -vf "settb=1/1000,setpts='(N*40+mod(N*N*13\,29))/1000/TB'" \
  -fps_mode passthrough -enc_time_base 1/1000
px() {  # px FILE FRAME X Y -> raw Y at (X,Y) rounded to a multiple of 4 ("~N"; absorbs codec error)
  local v=$(ffmpeg -v error -i $1 -vf "select=eq(n\,$2),crop=2:2:${3}:${4}" -frames:v 1 \
    -f rawvideo -pix_fmt yuv420p - | od -An -tu1 -N1)
  print -r -- "~$(( (v + 2) / 4 * 4 ))"
}
st() { $S/stack.sh "$@" 2>/dev/null | sed 's/ [^ ]*$//'; print -r -- "exit=$pipestatus[1]" }  # drop path

check "probe" "$($S/probe.sh a.mp4 b.mp4)" $'frames=60 fps=30/1 size=320x240 a.mp4\nframes=40 fps=16/1 size=640x360 b.mp4'
check "probe missing" "$($S/probe.sh nope.mp4 2>/dev/null; print $?)" "2"
check "verify match" "$($S/verify.sh a.mp4 --frames 60 --fps 30 --size 320x240 >/dev/null; print $?)" "0"
check "verify rounded fps" "$($S/verify.sh c.mp4 --frames 10 --fps 29.97 >/dev/null; print $?)" "0"
check "verify mismatch" "$($S/verify.sh a.mp4 --frames 59 --fps 16; print $?)" \
  $'FAIL frames: got 60 want 59\nFAIL fps: got 30/1 want 16\n1'
check "stack heights+fps" "$(st -o o1.mp4 a.mp4 b.mp4)" $'ok frames=40 fps=30/1 size=746x240\nexit=0'
st -o o2.mp4 -f 10-29 a.mp4 b.mp4 >/dev/null
check "stack aligns index" "$(px o2.mp4 5 160 200) $(px o2.mp4 5 500 200)" "~60 ~60"
check "stack range clipped" "$(st -o o3.mp4 -f 30-50 -r 30000/1001 a.mp4 b.mp4)" \
  $'ok frames=10 fps=30000/1001 size=746x240\nexit=0'
check "stack pad" "$(st -o o4.mp4 --pad a.mp4 b.mp4)" $'ok frames=40 fps=30/1 size=960x360\nexit=0'
check "stack crop" "$(st -o o5.mp4 --crop 0.25,0.25,0.5,0.5 -H 480 a.mp4 b.mp4)" \
  $'ok frames=40 fps=30/1 size=1494x480\nexit=0'
check "stack crop outside" "$(st -o o9.mp4 --crop 0.5,0.5,0.9,0.9 a.mp4) $([[ -e o9.mp4 ]] && print made)" "exit=2 "
check "stack label escaping" "$(st -o o6.mp4 -l 'x: 100%' -l 'y\z' a.mp4 b.mp4 | tail -1)" "exit=0"
sum=$(sha256sum o1.mp4)
check "stack no overwrite" "$(st -o o1.mp4 a.mp4 b.mp4) $(sha256sum o1.mp4 | cmp -s - <(print -r -- $sum) && print same)" \
  "exit=2 same"
check "stack vfr rate" "$($S/probe.sh v.mp4 | cut -d' ' -f2)"$'\n'"$(st -o o7.mp4 v.mp4)" \
  $'fps=2000/1\nok frames=30 fps=30000/1193 size=320x240\nexit=0'
check "stack fast rate warn" "$($S/stack.sh -o o8.mp4 h.mp4 2>&1 >/dev/null | grep -c 'above 120')" "1"

cd /; [[ $tmp == /tmp/* ]] && rm -rf $tmp
print -r -- "--- $SBX_FAILS failure(s)"
exit $(( SBX_FAILS > 0 ))
