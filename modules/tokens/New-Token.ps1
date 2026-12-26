param([ValidateSet(16,32,64,128)][int]$Length=32)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Windows.Forms
$rng=[Security.Cryptography.RandomNumberGenerator]::Create()
try {
    $bytes=New-Object byte[] ($Length / 2)
    $rng.GetBytes($bytes)
    $token=[BitConverter]::ToString($bytes).Replace('-','').ToLowerInvariant()
    [Windows.Forms.Clipboard]::SetText($token)
} catch {
    [void][Windows.Forms.MessageBox]::Show($_.Exception.Message,'Token')
    exit 1
} finally { $rng.Dispose() }
