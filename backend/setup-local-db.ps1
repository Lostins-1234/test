# PowerShell script to set up local PostgreSQL database
# This is a workaround if Neon connection continues to fail

Write-Host "=== Local PostgreSQL Database Setup ===" -ForegroundColor Cyan
Write-Host ""

# Check if PostgreSQL is installed
$pgPath = Get-Command psql -ErrorAction SilentlyContinue

if (-not $pgPath) {
    Write-Host "PostgreSQL is not installed or not in PATH." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Options:" -ForegroundColor Cyan
    Write-Host "1. Install PostgreSQL from: https://www.postgresql.org/download/windows/" -ForegroundColor White
    Write-Host "2. Or use Docker (if available): docker run --name fuel-eu-db -e POSTGRES_PASSWORD=postgres -e POSTGRES_DB=fuel_eu -p 5432:5432 -d postgres:15" -ForegroundColor White
    Write-Host ""
    Write-Host "After installing PostgreSQL, run this script again." -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ PostgreSQL found at: $($pgPath.Source)" -ForegroundColor Green
Write-Host ""

# Prompt for password
$pgPassword = Read-Host "Enter PostgreSQL password (default: postgres)" 
if ([string]::IsNullOrWhiteSpace($pgPassword)) {
    $pgPassword = "postgres"
}

# Create database
Write-Host "Creating database 'fuel_eu'..." -ForegroundColor Yellow
$env:PGPASSWORD = $pgPassword
$createDbResult = & psql -U postgres -c "CREATE DATABASE fuel_eu;" 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Database created successfully!" -ForegroundColor Green
} elseif ($createDbResult -match "already exists") {
    Write-Host "⚠️  Database already exists (this is OK)" -ForegroundColor Yellow
} else {
    Write-Host "❌ Error creating database:" -ForegroundColor Red
    Write-Host $createDbResult
    exit 1
}

# Update .env file
Write-Host ""
Write-Host "Updating .env file..." -ForegroundColor Yellow

$envContent = @"
DATABASE_URL="postgresql://postgres:$pgPassword@localhost:5432/fuel_eu?schema=public"
PORT=3001
NODE_ENV=development
"@

$envContent | Set-Content .env
Write-Host "✅ .env file updated!" -ForegroundColor Green

Write-Host ""
Write-Host "=== Next Steps ===" -ForegroundColor Cyan
Write-Host "1. Test connection: node test-connection.js" -ForegroundColor White
Write-Host "2. Run migrations: npx prisma migrate dev" -ForegroundColor White
Write-Host "3. Seed database: npm run db:seed" -ForegroundColor White
Write-Host "4. Start server: npm run dev" -ForegroundColor White

