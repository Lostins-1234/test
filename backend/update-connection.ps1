# PowerShell script to update DATABASE_URL in .env file
# Usage: .\update-connection.ps1 "postgresql://user:pass@host/db?sslmode=require"

param(
    [Parameter(Mandatory=$true)]
    [string]$ConnectionString
)

$envFile = ".env"
$backupFile = ".env.backup"

# Create backup
if (Test-Path $envFile) {
    Copy-Item $envFile $backupFile
    Write-Host "✅ Created backup: $backupFile" -ForegroundColor Green
}

# Read current .env content
$content = Get-Content $envFile -Raw

# Replace DATABASE_URL line
$newContent = $content -replace 'DATABASE_URL="[^"]*"', "DATABASE_URL=`"$ConnectionString`""

# Write updated content
$newContent | Set-Content $envFile

Write-Host "✅ Updated .env file with new connection string" -ForegroundColor Green
Write-Host ""
Write-Host "Testing connection..." -ForegroundColor Yellow
node test-connection.js

