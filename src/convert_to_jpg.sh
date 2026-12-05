#!/bin/bash

set -euo pipefail

IMG_DIR="${IMG_DIR:-/home/csae8092/Bilder/leopold/oela}"
OUT_DIR="$IMG_DIR/jpgs"

if [[ ! -d "$IMG_DIR" ]]; then
    echo "IMG_DIR does not exist: $IMG_DIR" >&2
    exit 1
fi

shopt -s nullglob nocaseglob
images=()
for image in "$IMG_DIR"/*.tif; do
    [[ -f "$image" ]] && images+=("$image")
done

if (( ${#images[@]} == 0 )); then
    echo "No .tif images found in $IMG_DIR"
    exit 0
fi

mkdir -p "$OUT_DIR"
temp_dir=$(mktemp -d "$OUT_DIR/.convert.XXXXXXXX")
temp_image="$temp_dir/image.jpg"
trap 'rm -f -- "$temp_image"; rmdir -- "$temp_dir"' EXIT

total=${#images[@]}
for i in "${!images[@]}"; do
    image="${images[i]}"
    name="${image##*/}"
    output="$OUT_DIR/${name%.*}.jpg"

    if [[ -e "$output" || -L "$output" ]]; then
        printf '[%d/%d] Skipping %s (already exists)\n' "$((i + 1))" "$total" "$name"
        continue
    fi

    printf '[%d/%d] Converting %s\n' "$((i + 1))" "$total" "$name"
    pages=$(identify -ping -format '%n ' "$image")
    if [[ "$pages" != "1 " ]]; then
        echo "Cannot convert a multi-page TIFF to one JPEG: $image" >&2
        exit 1
    fi
    convert "$image" -colorspace sRGB -background white -alpha remove -alpha off \
        -strip -sampling-factor 4:2:0 -interlace Plane -quality 85 "$temp_image"
    mv -- "$temp_image" "$output"
done