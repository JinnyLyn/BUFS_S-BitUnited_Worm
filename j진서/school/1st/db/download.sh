#!/bin/bash

LOG_DIR="logs"
mkdir -p "$LOG_DIR"

for txt in week*_*.txt; do
  echo " Processing $txt..."

  folder_name="${txt%.txt}"
  mkdir -p "$folder_name"

  index=1
  while IFS= read -r url; do
    [ -z "$url" ] && continue

    filename=$(printf "part%03d.mp4" "$index")
    out_path="$folder_name/$filename"

    if [ -f "$out_path" ]; then
      echo " $out_path already exists"
      ((index++))
      continue
    fi

    echo " Downloading part $dinex -> $out_path"

    success=0
    for i in {1..3}; do
      wget -q --show-progress -O "$out_path" "$url" && success=1 && break
      echo " Attempt $i failed for $url"
      sleep 1
    done

    if [ "$success" -eq 1 ]; then
      echo "$url" >> "$LOG_DIR/${folder_name}_success.log"
    else
      echo "$url" >> "$LOG_DIR/${folder_name}_failed.log"
      echo " Failed to download: $url"
    fi

    ((index++))
  done < "$txt"

  echo ""
done

echo " All downloads finished. Logs in '$LOG_DIR'."
