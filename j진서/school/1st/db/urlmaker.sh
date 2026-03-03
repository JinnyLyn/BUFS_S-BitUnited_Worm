#!/bin/bash

for file in week*_*txt; do
  echo "Processing $file ..."
  sed -i 1d "$file" | awk '!seen[$0]++' "$file" > "${file}.tmp" && mv -f "${file}.tmp" "$file"
done

echo "All files processed."
