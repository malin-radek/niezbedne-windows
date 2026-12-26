$ErrorActionPreference='Stop'
$target=Join-Path $env:LOCALAPPDATA 'NiezbedneWindows\tokens'
New-Item -ItemType Directory -Path $target -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'New-Token.ps1') -Destination $target -Force
$exe=Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$script=Join-Path $target 'New-Token.ps1'
foreach ($location in @('Directory\Background','DesktopBackground')) {
    $key="HKCU:\Software\Classes\$location\shell\NiezbedneWindows.GenerateToken"
    New-Item -Path $key -Force | Out-Null
    New-ItemProperty -Path $key -Name MUIVerb -Value 'Generuj token' -Force | Out-Null
    New-ItemProperty -Path $key -Name SubCommands -Value '' -Force | Out-Null
    New-Item -Path "$key\shell" -Force | Out-Null
    foreach ($length in @(16,32,64,128)) {
        $child="$key\shell\Token$('{0:D3}' -f $length)"
        New-Item -Path $child -Force | Out-Null
        Set-Item -Path $child -Value "$length znakow HEX"
        New-Item -Path "$child\command" -Force | Out-Null
        Set-Item -Path "$child\command" -Value ('"{0}" -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File "{1}" -Length {2}' -f $exe,$script,$length)
    }
}
