#!/bin/bash
set -euo pipefail
trap 's=$?; if [ "$s" != 0 ]; then echo "Installation stopped. No success is claimed. See the error above."; fi; read -r -p "Press Enter to close..." unused' EXIT
echo "Albanian spelling + hyphenation for Adobe InDesign"
if pgrep -fl '^/Applications/Adobe InDesign[^/]*/Adobe InDesign[^/]*\.app/Contents/MacOS/Adobe InDesign[^/]*$'; then
  echo "Save your documents and quit InDesign, then run this installer again."
  exit 1
else
  process_status=$?
  if [ "$process_status" -ne 1 ]; then echo "Cannot check running applications. Stopping."; exit 1; fi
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
# Never register a new language or edit the signed plugin configuration.
for service in SpellingService UserDictionaryService HyphenationService; do
  entries=$(/usr/libexec/PlistBuddy -c "Print :ALPlugInLanguages:$service" "$plugin/Info.plist")
  if printf '%s\n' "$entries" | grep -Eq '^[[:space:]]*sq_AL[[:space:]]*$'; then
    echo "Old Albanian registration detected. Restore your original Info.plist first; see README."
    exit 1
  fi
done
echo "This replaces English: Canadian with Albanian in the selected installation."
echo "Documents using Canadian English will use Albanian rules on this computer."
read -r -p "Type INSTALL to continue: " answer
[ "$answer" = INSTALL ] || exit 0
dest="$plugin/SharedSupport/Dictionaries/en_CA"
for file in en_CA.aff en_CA.dic hyph_en_CA.dic; do test -s "$dest/$file"; done
backup="$dest/Albanian-slot-original-v2"
if [ -e "$backup" ] && [ ! -f "$backup/COMPLETE" ]; then
  echo "Incomplete backup found at $backup. Stop and inspect it before retrying."; exit 1
fi
sudo -v
if [ ! -d "$backup" ]; then
  sudo mkdir "$backup"
  for file in en_CA.aff en_CA.dic hyph_en_CA.dic; do sudo cp -p "$dest/$file" "$backup/$file"; done
  sudo touch "$backup/COMPLETE"
fi
echo "Original backup (retained across reruns): $backup"
rollback() {
  echo "Installation failed. Restoring Canadian dictionaries..."
  for file in en_CA.aff en_CA.dic hyph_en_CA.dic; do sudo cp -p "$backup/$file" "$dest/$file" || true; done
}
trap 'rollback' ERR
for suffix in aff dic; do sudo install -m 644 "$stage/sq_AL.$suffix" "$dest/en_CA.$suffix"; done
sudo install -m 644 "$stage/hyph_sq_AL.dic" "$dest/hyph_en_CA.dic"
for suffix in aff dic; do cmp "$stage/sq_AL.$suffix" "$dest/en_CA.$suffix"; done
cmp "$stage/hyph_sq_AL.dic" "$dest/hyph_en_CA.dic"
trap - ERR
echo "Files installed. Select English: Canadian for Albanian text."
echo "Verify User Dictionary hyphenation in Canadian and USA English before production use."

