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
    $doc.Load($plist)
    foreach ($service in @('SpellingService', 'UserDictionaryService', 'HyphenationService')) {
        $array = $doc.SelectSingleNode("//key[text()='ALPlugInLanguages']/following-sibling::dict[1]/key[text()='$service']/following-sibling::*[1][self::array]")
        if ($null -eq $array) { throw 'Unsupported configuration.' }
        if ($array.SelectSingleNode("string[text()='sq_AL']")) { throw 'Old Albanian registration detected. Restore the original Info.plist first; see README.' }
    }
    Write-Host 'EXPERIMENTAL: Windows has not been tested.'
    Write-Host 'English: Canadian will use Albanian spelling and hyphenation in this installation.'
    if ((Read-Host 'Type INSTALL to continue') -cne 'INSTALL') { return }
    $dest = Join-Path $plugin 'Dictionaries\en_CA'
    $mapping = @{ 'sq_AL.aff'='en_CA.aff'; 'sq_AL.dic'='en_CA.dic'; 'hyph_sq_AL.dic'='hyph_en_CA.dic' }
    foreach ($name in $mapping.Values) {
        if (-not (Test-Path (Join-Path $dest $name))) { throw "Missing Canadian dictionary: $name" }
    }
    $backup = Join-Path $dest 'Albanian-slot-original-v2'
    if ((Test-Path $backup) -and -not (Test-Path (Join-Path $backup 'COMPLETE'))) { throw "Incomplete backup: $backup" }
    if (-not (Test-Path $backup)) {
        New-Item $backup -ItemType Directory | Out-Null
        foreach ($name in $mapping.Values) { Copy-Item (Join-Path $dest $name) (Join-Path $backup $name) }
        New-Item (Join-Path $backup 'COMPLETE') -ItemType File | Out-Null
    }
    Write-Host "Original backup (retained across reruns): $backup"
    try {
        foreach ($source in $mapping.Keys) {
            $target = Join-Path $dest $mapping[$source]
            Copy-Item (Join-Path $stage $source) $target -Force
            if ((Get-FileHash (Join-Path $stage $source)).Hash -ne (Get-FileHash $target).Hash) { throw "Verification failed: $source" }
        }
    } catch {
        foreach ($name in $mapping.Values) { Copy-Item (Join-Path $backup $name) (Join-Path $dest $name) -Force }
        throw
    }
    Write-Host 'Installed. Select English: Canadian for Albanian. Verify both Canadian and USA hyphenation.' -ForegroundColor Green

} catch {
    Write-Host ("Installation stopped: " + $_.Exception.Message) -ForegroundColor Red
    Write-Host 'If a backup path was printed, it contains the original configuration.'
} finally {
    Read-Host 'Press Enter to close'
}

