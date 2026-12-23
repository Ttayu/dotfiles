#!/usr/bin/env bash
# Compare a rendered file with what was expected. Exit 0 and print "ok ..." only if every given field
# matches; otherwise print one "FAIL field: got X want Y" line per mismatch and exit 1 (2: usage/probe error).
#   verify.sh OUT --frames N [--fps RATE] [--size WxH]
# RATE may be NUM/DEN or a decimal. It matches within 0.005 because a rate written with two decimals
# (29.97 for 30000/1001) is off by at most that.
set -u
usage() { echo "usage: verify.sh OUT --frames N [--fps RATE] [--size WxH]" >&2; exit 2; }
(( $# >= 3 )) || usage
out=$1; shift
want_frames= want_fps= want_size=
while (( $# )); do
  (( $# >= 2 )) || usage
  case $1 in --frames) want_frames=$2 ;; --fps) want_fps=$2 ;; --size) want_size=$2 ;; *) usage ;; esac
  shift 2
done
[[ -n $want_frames ]] || usage

line=$("${0%/*}/probe.sh" "$out") || exit 2
read -r f r s _ <<<"$line"
got_frames=${f#frames=} got_fps=${r#fps=} got_size=${s#size=}

fail=0
[[ $got_frames == "$want_frames" ]] || { echo "FAIL frames: got $got_frames want $want_frames"; fail=1; }
if [[ -n $want_fps ]] && ! awk -v a="$got_fps" -v b="$want_fps" '
    function val(x,  p) { return split(x, p, "/") == 2 ? p[1] / p[2] : x + 0 }
    BEGIN { d = val(a) - val(b); exit !(d < 0.005 && d > -0.005) }'; then
  echo "FAIL fps: got $got_fps want $want_fps"; fail=1
fi
[[ -z $want_size || $got_size == "$want_size" ]] || { echo "FAIL size: got $got_size want $want_size"; fail=1; }
(( fail )) || echo "ok $line"
exit $fail
