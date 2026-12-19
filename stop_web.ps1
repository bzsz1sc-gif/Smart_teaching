$ErrorActionPreference = 'Stop'
$target = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot 'smart_teaching_web.exe'))
foreach ($running in @(Get-Process -Name smart_teaching_web -ErrorAction SilentlyContinue)) {
    if ($running.Path -and [StringComparer]::OrdinalIgnoreCase.Equals($running.Path, $target)) {
        Stop-Process -Id $running.Id -ErrorAction Stop
        $running.WaitForExit()
        Write-Host "Stopped project server (PID $($running.Id))."
    }
}
