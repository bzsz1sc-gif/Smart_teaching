$ErrorActionPreference = 'Stop'
try {
    $binaries = @('smart_teaching.exe', 'smart_teaching_web.exe', 'test_user.exe')
    foreach ($binary in $binaries) {
        $source = Join-Path $PSScriptRoot "build\release\$binary"
        if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw "Build output is missing: $binary" }
    }
    foreach ($binary in $binaries) {
        $target = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot $binary))
        $processName = [IO.Path]::GetFileNameWithoutExtension($binary)
        foreach ($running in @(Get-Process -Name $processName -ErrorAction SilentlyContinue)) {
            # A matching name alone is insufficient: never stop another checkout.
            if ($running.Path -and [StringComparer]::OrdinalIgnoreCase.Equals($running.Path, $target)) {
                Write-Host "Stopping previous project process: $binary (PID $($running.Id))"
                Stop-Process -Id $running.Id -ErrorAction Stop
                if (-not $running.WaitForExit(5000)) { throw "The previous process did not stop: $binary" }
            }
        }
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot "build\release\$binary") -Destination $target -Force
    }
    Write-Host 'Installed all freshly compiled programs.'
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
