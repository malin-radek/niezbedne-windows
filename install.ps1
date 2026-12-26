$ErrorActionPreference = 'Stop'
$failed = @()
foreach ($module in Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'modules') -Directory | Sort-Object Name) {
    $installer = Join-Path $module.FullName 'install.ps1'
    if (-not (Test-Path -LiteralPath $installer)) { continue }
    try {
        & $installer
        Write-Host "[OK] $($module.Name)" -ForegroundColor Green
    } catch {
        $failed += $module.Name
        Write-Warning "$($module.Name): $_"
    }
}
if ($failed.Count) { throw "Failed modules: $($failed -join ', ')" }
