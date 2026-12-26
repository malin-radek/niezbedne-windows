$ErrorActionPreference = 'Stop'
$target = Join-Path $env:LOCALAPPDATA 'NiezbedneWindows\clipboard'
New-Item -ItemType Directory -Path $target -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'Save-Clipboard.ps1') -Destination $target -Force
$exe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$script = Join-Path $target 'Save-Clipboard.ps1'
foreach ($location in @('Directory\Background','DesktopBackground')) {
    $key = "HKCU:\Software\Classes\$location\shell\NiezbedneWindows.SaveClipboard"
    New-Item -Path $key -Force | Out-Null
    Set-Item -Path $key -Value 'Zapisz schowek do pliku'
    New-ItemProperty -Path $key -Name Icon -Value 'shell32.dll,259' -Force | Out-Null
    New-Item -Path "$key\command" -Force | Out-Null
    $folder = if ($location -eq 'DesktopBackground') { [Environment]::GetFolderPath('DesktopDirectory') } else { '%V' }
    Set-Item -Path "$key\command" -Value ('"{0}" -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File "{1}" -Folder "{2}"' -f $exe,$script,$folder)
}
