# Installation suspended — hyphenation regression

**Do not run or share the current installer or ZIP.** On macOS InDesign 2027, registering Albanian with this installer was followed by hyphenation failing for English and other languages. Restoring the original plugin Info.plist restored English dictionary hyphenation. A corrected Albanian installation has not yet been validated. Windows remains untested.

If affected: quit InDesign and restore the original Info.plist backup created for that same installation. Preserve the current file first. Do not restore a backup from a different Adobe version. Existing dictionary files can remain while testing the restored configuration. Confirm recovery with User Dictionary → English: USA → communication → Hyphenate; break markers should appear.

The previous installation instructions below are retained for investigation only.

---

# Albanian for Adobe InDesign

Install Albanian spell-checking and automatic hyphenation on macOS and Windows.

## Download

[Download the installer ZIP](https://github.com/fatonselani/albanian-indesign-installer/raw/refs/heads/main/Albanian-InDesign-Installer.zip)

Extract the ZIP before running. Internet access and administrator approval are required.

## macOS

1. Save documents and quit InDesign.
2. Double-click **Install-Mac.command**.
3. Select your InDesign installation and enter your Mac login password.
4. Reopen InDesign.

If macOS blocks the unsigned script, review it and use the normal **Open / Open Anyway** option. If execute permission is missing, open Terminal, type `bash ` followed by a space, drag the script into Terminal, and press Enter.

## Windows

1. Extract the ZIP with **Extract All**.
2. Save documents and quit InDesign.
3. Double-click **Install-Windows.cmd**, keeping the accompanying PS1 file in the same folder.
4. Approve the administrator prompt and choose your InDesign installation.

The launcher applies a PowerShell execution policy only to its own process; it does not change the permanent setting. Organization policies may prevent execution.

## Enable Albanian in your document

- Assign **Albanian** in the text language dropdown, or **Paragraph Style → Advanced Character Formats → Language**.
- Enable **Hyphenate** in the paragraph style.
- Use **Edit → Spelling → Check Spelling** to test.

The installer does not modify existing documents or styles. Review line breaks after changing the language.

## What it does

- Detects InDesign in standard installation locations and lets you choose one version.
- Downloads `sq_AL.aff`, `sq_AL.dic`, and `hyph_sq_AL.dic` from LibreOffice.
- Registers `sq_AL` for spelling, user dictionaries, and hyphenation.
- Saves a timestamped backup before changing configuration.
- Avoids duplicate language registration when rerun.

Repeat for other installed versions. Adobe updates may require reinstalling the dictionaries.

## Testing and compatibility

The underlying Mac installation procedure copied files successfully, but later functional testing revealed the regression described above. The packaged Mac script passed shell syntax checks and isolated plist tests, including repeated registration without duplicates.

**Windows has been reviewed but has not been run on a Windows computer.** Compatibility with every InDesign release is not guaranteed. This is an unsigned script package, not a signed app.

Mac discovery checks `/Applications`. Windows discovery checks standard Adobe folders in Program Files, using the Resources or Plug-Ins dictionary layout. Custom Windows paths are not supported.

## Restore

The installer prints its backup folder. Quit InDesign, restore that backup's `Info.plist` to its original location with administrator privileges, and restore the backed-up `sq_AL` folder if present. If no previous `sq_AL` folder was backed up, remove only the folder installed by this tool.

Do not restore an older configuration over a newer Adobe installation after an update. Failed writes may require manual restoration; automatic rollback is not implemented.

## Sources

- [LibreOffice Albanian dictionaries and upstream licensing](https://github.com/LibreOffice/dictionaries/tree/master/sq_AL)
- [Adobe's Hunspell installation instructions](https://helpx.adobe.com/indesign/desktop/language-and-proofing/manage-language-dictionaries/add-or-remove-hunspell-dictionary.html)

Dictionary data are downloaded from upstream and retain their original licenses. This project is not affiliated with Adobe or LibreOffice.
