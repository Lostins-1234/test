# PowerShell script to kill process using a specific port
# Usage: .\kill-port.ps1 [port_number]
# Default: kills process on port 3001

param(
    [int]$Port = 3001
)

Write-Host "Finding process using port $Port..." -ForegroundColor Cyan

$connection = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue | Select-Object -First 1

if ($connection) {
    $procId = $connection.OwningProcess
    $process = Get-Process -Id $procId -ErrorAction SilentlyContinue
    
    Write-Host "`nFound process:" -ForegroundColor Yellow
    Write-Host "  PID: $procId" -ForegroundColor White
    Write-Host "  Name: $($process.ProcessName)" -ForegroundColor White
    Write-Host "  Path: $($process.Path)" -ForegroundColor White
    
    $confirm = Read-Host "`nKill this process? (Y/N)"
    if ($confirm -eq 'Y' -or $confirm -eq 'y') {
        Stop-Process -Id $procId -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 1
        
        $verify = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue
        if (-not $verify) {
            Write-Host "`n✅ Process killed! Port $Port is now free." -ForegroundColor Green
        } else {
            Write-Host "`n⚠️  Process may still be running. Try again." -ForegroundColor Yellow
        }
    } else {
        Write-Host "Cancelled." -ForegroundColor Yellow
    }
} else {
    Write-Host "`n✅ No process found on port $Port. Port is free!" -ForegroundColor Green
}

