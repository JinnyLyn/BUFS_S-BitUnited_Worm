#!/bin/bash

mkdir -p output_vids

for folder in week*_*/; do
  echo " Merging: $folder"
  cd "$folder" || continue
  ls -v part*.mp4 | sed "s/^/file '/;s/$/'/" > filelist.txt

  output_name="${folder%/}.mp4"
  ffmpeg -loglevel error -f concat -safe 0 -i filelist.txt -c copy "../output_vids/$output_name"

  echo " Completed: output_vids/$output_name"
  cd ..
done

echo " Merging complete!"
