#!/bin/bash
set -euo pipefail
trap 's=$?; if [ "$s" != 0 ]; then echo "Installation stopped. No success is claimed. See the error above."; fi; read -r -p "Press Enter to close..." unused' EXIT
echo "Albanian spelling + hyphenation for Adobe InDesign"
if pgrep -if 'Adobe InDesign.*Contents/MacOS' >/dev/null; then
  echo "Save your documents and quit InDesign, then run this installer again."
  exit 1
fi
choices=()
while IFS= read -r p; do choices+=("$p"); done < <(find /Applications -path '*InDesign*' -name AdobeHunspellPlugin.bundle -type d 2>/dev/null)
if [ ${#choices[@]} -eq 0 ]; then echo "No supported InDesign installation found in /Applications."; exit 1; fi
echo "Choose the InDesign installation to update:"
select chosen in "${choices[@]}"; do [ -n "${chosen:-}" ] && break; done
plugin="$chosen/Contents"
stage="$(mktemp -d)"
echo "Downloading dictionaries from LibreOffice..."
for file in sq_AL.aff sq_AL.dic hyph_sq_AL.dic; do
  curl --fail --location --retry 3 --connect-timeout 20 --max-time 180 "https://raw.githubusercontent.com/LibreOffice/dictionaries/master/sq_AL/$file" -o "$stage/$file"
  test -s "$stage/$file"
  if head -c 200 "$stage/$file" | grep -qi '<html'; then echo "Invalid download"; exit 1; fi
done
cp "$plugin/Info.plist" "$stage/Info.plist"
for service in SpellingService UserDictionaryService HyphenationService; do
  key=":ALPlugInLanguages:$service"
  /usr/libexec/PlistBuddy -c "Print $key" "$stage/Info.plist" > "$stage/array"
  if ! grep -Eq '^[[:space:]]*sq_AL[[:space:]]*$' "$stage/array"; then
    /usr/libexec/PlistBuddy -c "Add $key: string sq_AL" "$stage/Info.plist"
  fi
done
plutil -lint "$stage/Info.plist"
sudo -v
backup="$plugin/Albanian-backup-$(date +%Y%m%d-%H%M%S)-$$"
sudo mkdir "$backup"
sudo cp -p "$plugin/Info.plist" "$backup/Info.plist"
dest="$plugin/SharedSupport/Dictionaries/sq_AL"
if [ -d "$dest" ]; then sudo cp -Rp "$dest" "$backup/sq_AL"; fi
echo "Backup: $backup"
sudo mkdir -p "$dest"
for file in sq_AL.aff sq_AL.dic hyph_sq_AL.dic; do sudo install -m 644 "$stage/$file" "$dest/$file"; done
sudo install -m 644 "$stage/Info.plist" "$plugin/Info.plist"
for file in sq_AL.aff sq_AL.dic hyph_sq_AL.dic; do cmp "$stage/$file" "$dest/$file"; done
plutil -lint "$plugin/Info.plist"
echo "Installed. Reopen InDesign, select Albanian for your text, and enable Hyphenate."
