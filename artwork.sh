#!/usr/bin/env bash
# Turns a player's cover into a small picture of the plugin's own, so that Qt
# never opens what the player names. The bytes read, the time taken, the size of
# the picture and the memory spent decoding it are all capped.
#
#   artwork.sh file <path> <folder>
#   artwork.sh https <address> <folder>
#
# Prints the copy's path. On any doubt it prints nothing and fails.
set -euo pipefail
umask 077

kind=$1 source=$2 folder=$3
max_bytes=$((8 * 1024 * 1024))

mkdir -p -- "$folder"
raw=$(mktemp "$folder/raw-XXXXXXXX")
picture=
kept=
cleanup() {
  rm -f -- "$raw"
  if [[ -n $picture && -z $kept ]]; then rm -f -- "$picture"; fi
}
trap cleanup EXIT

case $kind in
  file)
    [[ -f $source ]] # a pipe or a device would never end
    head -c "$((max_bytes + 1))" -- "$source" >"$raw"
    ;;
  https)
    # -q skips ~/.curlrc and -g keeps brackets literal. No redirect is followed.
    curl -q -g --silent --fail --proto '=https' --connect-timeout 3 --max-time 5 \
      --max-filesize "$max_bytes" --output "$raw" "$source"
    ;;
  *) exit 2 ;;
esac

size=$(stat -c %s -- "$raw")
((size > 0 && size <= max_bytes))

# The first bytes choose the decoder, and only these three are let through.
case $(od -An -tx1 -N12 -- "$raw" | tr -d ' \n') in
  89504e470d0a1a0a*) format=png ;;
  ffd8ff*) format=jpeg ;;
  52494646????????57454250) format=webp ;;
  *) exit 3 ;;
esac

limits=(-limit width 6000 -limit height 6000 -limit memory 256MiB -limit map 512MiB
  -limit disk 0 -limit thread 2 -limit time 5)

# A large JPEG is read at a reduced size, or it would not fit in that memory. The
# hint would blow a small one up, so the header is looked at first.
hint=()
if [[ $format == jpeg ]]; then
  size=$(magick identify "${limits[@]}" -ping -format '%w %h' "jpeg:${raw}[0]")
  if ((${size% *} > 2048 || ${size#* } > 2048)); then hint=(-define jpeg:size=2048x2048); fi
fi

picture=$(mktemp "$folder/cover-XXXXXXXX")
magick "${limits[@]}" "${hint[@]}" "$format:${raw}[0]" \
  -thumbnail '1024x1024>' -background black -alpha remove -quality 92 "jpeg:$picture"
[[ -s $picture ]]

kept=1
printf '%s\n' "$picture"
