# Albanian for Adobe InDesign — v2

Albanian spelling and hyphenation through the **English: Canadian** dictionary slot.

[Download installer ZIP](https://github.com/fatonselani/albanian-indesign-installer/raw/refs/heads/main/Albanian-InDesign-Installer.zip)

## Important change from v1

v1 registered a new Albanian language by editing `Info.plist`. In our macOS testing this stopped hyphenation in multiple languages. Restoring the original configuration restored English hyphenation.

**Do not use old copies of v1.** v2 does not write `Info.plist` or register a new language. It replaces the existing Canadian-English dictionary files with Albanian data.

## Tradeoff

Select **English: Canadian** for Albanian text, including in paragraph styles. Genuine Canadian-English checking is replaced in the selected InDesign installation. English: USA and other language files are not changed.

Documents retain the Canadian-English language label. Collaborators need the same setup for consistent composition. Check PDF language/accessibility metadata separately; this workaround does not correctly label Albanian text semantically.

## Install

Save documents and quit all InDesign versions. Extract the ZIP.

- **Mac:** open `Install-Mac.command`, choose the installation, and type `INSTALL` to accept the Canadian-slot replacement. Enter your Mac password when requested.
- **Windows (experimental):** open `Install-Windows.cmd`, approve the administrator prompt, choose the installation, and type `INSTALL`. Keep the PS1 alongside the CMD.

Internet access is required for LibreOffice dictionary downloads. Scripts are unsigned. On Mac, if execute permission is missing, type `bash ` in Terminal, drag the command file into it, and press Enter. Organization security policies may prevent execution.

## Upgrading from v1

v2 stops if it detects the old `sq_AL` registrations. First restore the original `Info.plist` backup **from that same installation/version**, with InDesign closed. Do not restore an older backup after an Adobe version update. The original v1 backup may be named `Info.plist.backup-...` or be inside `Albanian-backup-...`.

Confirm English: USA dictionary hyphenation works before running v2. Existing `sq_AL` files may remain; v2 downloads fresh data.

## Verify in InDesign

1. Open **Edit → Spelling → User Dictionary**.
2. Select **English: Canadian**, enter `institucioneve`, and click **Hyphenate**.
3. Check for tilde break markers. Do not click Add.
4. Repeat with **English: USA → communication**.
5. For Albanian document text, select **English: Canadian** and enable **Hyphenate**.
6. Test spell-checking on known correct and misspelled Albanian words.

Copying files successfully is not proof that the application loaded them. Verify before production use.

## Backups and restore

v2 stores the three previous Canadian dictionary files in `Albanian-slot-original-v2` inside the selected `en_CA` directory. It keeps this first backup across reruns and attempts restoration if a copy/verification fails.

To undo, quit InDesign and copy `en_CA.aff`, `en_CA.dic`, and `hyph_en_CA.dic` from that backup to their parent `en_CA` folder using administrator privileges.

If you already installed the manual workaround, preserve your earlier backup in Documents: a first v2 run cannot reconstruct Canadian files already replaced manually. Adobe updates may overwrite this workaround.

## Validation status

The user reported the Canadian-slot workaround working in **InDesign 2027 Beta on macOS** on 7 December 2026. The packaged script is based on that procedure; it has not been verified end-to-end on every release. Separate spelling accuracy was not independently validated.

**Windows is untested.** Its installer uses the same file mapping, but no Windows runtime was available. Standard Program Files Adobe installations are supported; custom paths are not.

## Sources

- [LibreOffice Albanian dictionaries and licensing](https://github.com/LibreOffice/dictionaries/tree/master/sq_AL)
- [Adobe bug tracker discussion, including the existing-language workaround](https://indesign.uservoice.com/forums/601180-adobe-indesign-bugs/suggestions/32569186-hunspell-dictionaries-cannot-be-added-in-sierra-or)

Dictionary data retain their upstream licenses. This project is not affiliated with Adobe or LibreOffice.

