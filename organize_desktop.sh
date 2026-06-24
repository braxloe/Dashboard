#!/bin/bash
# Organizes ~/Desktop by moving files into categorized subfolders.

DESKTOP="$HOME/Desktop"

declare -A FOLDERS=(
  ["Images"]="jpg jpeg png gif bmp tiff tif webp heic svg ico"
  ["Videos"]="mp4 mov avi mkv m4v wmv flv webm"
  ["Audio"]="mp3 wav aac flac m4a ogg wma"
  ["Documents"]="pdf doc docx txt rtf odt pages md"
  ["Spreadsheets"]="xls xlsx csv numbers ods"
  ["Presentations"]="ppt pptx key odp"
  ["Archives"]="zip tar gz bz2 7z rar dmg pkg iso"
  ["Code"]="py js ts html css json xml yaml yml sh bash rb java c cpp h"
  ["Apps"]="app"
)

moved=0
skipped=0

for file in "$DESKTOP"/*; do
  [ -e "$file" ] || continue

  name=$(basename "$file")

  # Skip hidden files, this script itself, and the organized folders
  [[ "$name" == .* ]] && continue
  [[ "$name" == "organize_desktop.sh" ]] && continue

  # Skip directories that are already organized categories
  if [ -d "$file" ]; then
    is_category=false
    for folder in "${!FOLDERS[@]}"; do
      [[ "$name" == "$folder" ]] && is_category=true && break
    done
    $is_category && continue
  fi

  ext="${name##*.}"
  ext_lower="${ext,,}"
  target_folder=""

  for folder in "${!FOLDERS[@]}"; do
    for ext_match in ${FOLDERS[$folder]}; do
      if [[ "$ext_lower" == "$ext_match" ]]; then
        target_folder="$folder"
        break 2
      fi
    done
  done

  # Default bucket for unrecognized types
  if [ -z "$target_folder" ]; then
    target_folder="Other"
  fi

  dest="$DESKTOP/$target_folder"
  mkdir -p "$dest"

  # Avoid overwriting an existing file with the same name
  dest_file="$dest/$name"
  if [ -e "$dest_file" ]; then
    base="${name%.*}"
    ext_part="${name##*.}"
    [[ "$base" == "$name" ]] && ext_part="" || ext_part=".$ext_part"
    counter=1
    while [ -e "$dest/${base}_${counter}${ext_part}" ]; do
      ((counter++))
    done
    dest_file="$dest/${base}_${counter}${ext_part}"
  fi

  mv "$file" "$dest_file"
  echo "Moved: $name → $target_folder/"
  ((moved++))
done

echo ""
echo "Done. Moved $moved item(s)."
