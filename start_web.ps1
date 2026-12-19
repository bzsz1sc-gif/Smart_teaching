param([switch]$NoBrowser)

$ErrorActionPreference = 'Stop'
$serverProcess = $null
try {
    $serverProcess = Start-Process -FilePath (Join-Path $PSScriptRoot 'smart_teaching_web.exe') -WorkingDirectory $PSScriptRoot -NoNewWindow -PassThru
    $ready = $false
    for ($attempt = 0; $attempt -lt 20; $attempt++) {
        if ($serverProcess.HasExited) { throw 'The web server exited. Check the output above; port 8080 may already be in use.' }
        try {
            $request = [System.Net.HttpWebRequest]::Create('http://127.0.0.1:8080/')
            $request.Proxy = $null
            $request.Timeout = 1000
            $request.KeepAlive = $false
            $response = $request.GetResponse()
            try { $ready = ([int]$response.StatusCode -eq 200) } finally { $response.Close() }
            if ($ready) { break }
        } catch {
            Start-Sleep -Milliseconds 250
        }
    }
    if (-not $ready -or $serverProcess.HasExited) { throw 'The web server did not start at http://localhost:8080/. Check whether port 8080 is already in use.' }
    Write-Host 'Ready: http://127.0.0.1:8080/  (close this window or press Ctrl+C to stop)'
    if (-not $NoBrowser) { Start-Process 'http://127.0.0.1:8080/' }
    Wait-Process -Id $serverProcess.Id
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
} finally {
    if ($serverProcess -and -not $serverProcess.HasExited) { Stop-Process -Id $serverProcess.Id }
}
