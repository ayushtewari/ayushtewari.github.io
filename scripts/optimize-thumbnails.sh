#!/usr/bin/env bash

set -euo pipefail

readonly output_dir="assets/thumbnails"
mkdir -p "$output_dir"

node -e 'const d=require("./index.11tydata.js"); for (const p of d.publications) if (p.teaser) console.log(p.teaser)' |
sort -u |
while IFS= read -r source; do
    [[ -f "$source" ]] || continue

    filename="${source##*/}"
    stem="${filename%.*}"
    extension="${filename##*.}"
    extension="${extension:l}"

    case "$extension" in
        gif)
            ffmpeg -nostdin -hide_banner -loglevel error -y -i "$source" \
                -vf "fps=20,scale='min(480,iw)':-2:flags=lanczos" \
                -an -c:v libx264 -preset slow -crf 24 -pix_fmt yuv420p \
                -movflags +faststart "$output_dir/$stem.mp4"
            ffmpeg -nostdin -hide_banner -loglevel error -y -i "$source" \
                -vf "select=eq(n\,0),scale='min(480,iw)':-2:flags=lanczos" \
                -frames:v 1 -f image2pipe -c:v png - |
                magick png:- -strip -quality 82 "$output_dir/$stem.webp"
            ;;
        mp4|mov|webm)
            ffmpeg -nostdin -hide_banner -loglevel error -y -i "$source" \
                -vf "fps=20,scale='min(480,iw)':-2:flags=lanczos" \
                -an -c:v libx264 -preset slow -crf 24 -pix_fmt yuv420p \
                -movflags +faststart "$output_dir/$stem.mp4"
            ffmpeg -nostdin -hide_banner -loglevel error -y -i "$source" \
                -vf "thumbnail,scale='min(480,iw)':-2:flags=lanczos" \
                -frames:v 1 -f image2pipe -c:v png - |
                magick png:- -strip -quality 82 "$output_dir/$stem.webp"
            ;;
        png|jpg|jpeg|webp)
            magick "$source" -auto-orient -resize '480x480>' -strip \
                -quality 82 "$output_dir/$stem.webp"
            ;;
    esac
done
