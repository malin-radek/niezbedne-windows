param([Parameter(Mandatory=$true)][string]$Folder)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
try {
    $Folder = [IO.Path]::GetFullPath($Folder)
    $image = $null
    if ([Windows.Forms.Clipboard]::ContainsImage()) {
        $image = [Windows.Forms.Clipboard]::GetImage()
        $ext = '.png'
    } elseif ([Windows.Forms.Clipboard]::ContainsText()) {
        $content = [Windows.Forms.Clipboard]::GetText()
        $ext = '.txt'
    } else { throw 'Clipboard is empty or unsupported.' }
    $base = 'Clipboard_' + (Get-Date -Format 'yyyyMMdd_HHmmss')
    $i = 0
    do {
        $suffix = if ($i) { "_$i" } else { '' }
        $path = Join-Path $Folder ($base + $suffix + $ext)
        try { $stream = [IO.File]::Open($path,'CreateNew','Write','None'); break }
        catch [IO.IOException] { if (-not [IO.File]::Exists($path)) { throw }; $i++ }
    } while ($true)
    try {
        if ($image) { $image.Save($stream,[Drawing.Imaging.ImageFormat]::Png) }
        else { $bytes = [Text.UTF8Encoding]::new($false).GetBytes($content); $stream.Write($bytes,0,$bytes.Length) }
    } catch { $stream.Dispose(); Remove-Item -LiteralPath $path -ErrorAction SilentlyContinue; throw }
    finally { $stream.Dispose(); if ($image) { $image.Dispose() } }
    $shell = New-Object -ComObject Shell.Application
    $selected = $false
    foreach ($window in $shell.Windows()) {
        try {
            if ($window.Document.Folder.Self.Path -ne $Folder) { continue }
            $item = $window.Document.Folder.ParseName([IO.Path]::GetFileName($path))
            for ($n=0; -not $item -and $n -lt 10; $n++) {
                Start-Sleep -Milliseconds 100
                $item = $window.Document.Folder.ParseName([IO.Path]::GetFileName($path))
            }
            if ($item) {
                # SVSI_SELECT | DESELECTOTHERS | ENSUREVISIBLE | FOCUSED | EDIT
                $window.Document.SelectItem($item,31)
                $selected = $true
                break
            }
        } catch { continue }
    }
    if (-not $selected) {
        # Open the saved file's folder and select it; desktop rename is best effort.
        Start-Process explorer.exe -ArgumentList ('/select,"' + $path + '"')
        for ($n=0; $n -lt 20 -and -not $selected; $n++) {
            Start-Sleep -Milliseconds 150
            foreach ($window in $shell.Windows()) {
                try {
                    if ($window.Document.Folder.Self.Path -ne $Folder) { continue }
                    $item = $window.Document.Folder.ParseName([IO.Path]::GetFileName($path))
                    if ($item) { $window.Document.SelectItem($item,31); $selected = $true; break }
                } catch { continue }
            }
        }
    }
} catch {
    [void][Windows.Forms.MessageBox]::Show($_.Exception.Message,'Clipboard')
    exit 1
}
