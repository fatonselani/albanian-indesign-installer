$ErrorActionPreference = 'Stop'
try {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        $argsList = '-NoProfile -ExecutionPolicy Bypass -File "' + $PSCommandPath + '"'
        Start-Process powershell.exe -Verb RunAs -ArgumentList $argsList -Wait
        exit
    }
    Write-Host 'Albanian spelling + hyphenation for Adobe InDesign'
    if (Get-Process -Name InDesign -ErrorAction SilentlyContinue) { throw 'Save your work and quit InDesign, then run again.' }
    $roots = @($env:ProgramFiles, ${env:ProgramFiles(x86)}) | Where-Object { $_ } | Select-Object -Unique
    $found = @()
    foreach ($root in $roots) {
        $adobe = Join-Path $root 'Adobe'
        if (Test-Path $adobe) {
            foreach ($app in Get-ChildItem $adobe -Directory -Filter '*InDesign*') {
                foreach ($sub in @('Resources', 'Plug-Ins')) {
                    $candidate = Join-Path $app.FullName "$sub\Dictionaries\LILO\Linguistics\Providers\Plugins2\AdobeHunspellPlugin"
                    if (Test-Path (Join-Path $candidate 'Info.plist')) { $found += $candidate }
                }
            }
        }
    }
    $found = @($found | Select-Object -Unique)
    if ($found.Count -eq 0) { throw 'No supported installation found in Program Files. Custom installation paths are not supported by this version.' }
    for ($i = 0; $i -lt $found.Count; $i++) { Write-Host ("{0}. {1}" -f ($i + 1), $found[$i]) }
    $number = 0
    $answer = Read-Host 'Enter installation number'
    if (-not [int]::TryParse($answer, [ref]$number) -or $number -lt 1 -or $number -gt $found.Count) { throw 'Invalid selection.' }
    $plugin = $found[$number - 1]
    $stage = Join-Path ([IO.Path]::GetTempPath()) ([Guid]::NewGuid().ToString())
    New-Item $stage -ItemType Directory | Out-Null
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $files = @('sq_AL.aff', 'sq_AL.dic', 'hyph_sq_AL.dic')
    foreach ($file in $files) {
        $target = Join-Path $stage $file
        Invoke-WebRequest -UseBasicParsing -TimeoutSec 180 -Uri "https://raw.githubusercontent.com/LibreOffice/dictionaries/master/sq_AL/$file" -OutFile $target
        if ((Get-Item $target).Length -eq 0 -or (Get-Content $target -TotalCount 1) -match '<html') { throw "Invalid download: $file" }
    }
    $plist = Join-Path $plugin 'Info.plist'
    $doc = New-Object System.Xml.XmlDocument
    $doc.XmlResolver = $null
    $doc.PreserveWhitespace = $true
    $doc.Load($plist)
    foreach ($service in @('SpellingService', 'UserDictionaryService', 'HyphenationService')) {
        $array = $doc.SelectSingleNode("//key[text()='ALPlugInLanguages']/following-sibling::dict[1]/key[text()='$service']/following-sibling::*[1][self::array]")
        if ($null -eq $array) { throw "Unsupported configuration: $service array not found." }
        if ($null -eq $array.SelectSingleNode("string[text()='sq_AL']")) {
            $entry = $doc.CreateElement('string')
            $entry.InnerText = 'sq_AL'
            [void]$array.AppendChild($entry)
        }
    }
    $newPlist = Join-Path $stage 'Info.plist'
    $doc.Save($newPlist)
    $backup = Join-Path $plugin ('Albanian-backup-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [Guid]::NewGuid().ToString('N'))
    New-Item $backup -ItemType Directory | Out-Null
    Copy-Item $plist (Join-Path $backup 'Info.plist')
    $dest = Join-Path $plugin 'Dictionaries\sq_AL'
    if (Test-Path $dest) { Copy-Item $dest (Join-Path $backup 'sq_AL') -Recurse }
    Write-Host "Backup: $backup"
    New-Item $dest -ItemType Directory -Force | Out-Null
    foreach ($file in $files) { Copy-Item (Join-Path $stage $file) (Join-Path $dest $file) -Force }
    Copy-Item $newPlist $plist -Force
    foreach ($file in $files) {
        if ((Get-FileHash (Join-Path $stage $file)).Hash -ne (Get-FileHash (Join-Path $dest $file)).Hash) { throw "Verification failed: $file" }
    }
    if ((Get-FileHash $newPlist).Hash -ne (Get-FileHash $plist).Hash) { throw 'Configuration verification failed.' }
    Write-Host 'Installed. Reopen InDesign, select Albanian for your text, and enable Hyphenate.' -ForegroundColor Green
} catch {
    Write-Host ("Installation stopped: " + $_.Exception.Message) -ForegroundColor Red
    Write-Host 'If a backup path was printed, it contains the original configuration.'
} finally {
    Read-Host 'Press Enter to close'
}
