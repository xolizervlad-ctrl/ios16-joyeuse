# Pushes this folder to YOUR (empty) GitHub repo. Run via push_to_github.bat.
Set-Location $PSScriptRoot
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "Git is not installed. Get it from https://git-scm.com/download/win and run again." -ForegroundColor Red; exit 1
}
$url = Read-Host "Paste your empty GitHub repo URL (https://github.com/USER/REPO.git)"
if ($url -notmatch '^https://github\.com/.+/.+') { Write-Host "That does not look like a GitHub repo URL." -ForegroundColor Red; exit 1 }
if (-not (Test-Path .git)) { git init -b main | Out-Null }
if (-not (git config user.name))  { $n = Read-Host "Git name (for commits)";  git config user.name  $n }
if (-not (git config user.email)) { $e = Read-Host "Git email (for commits)"; git config user.email $e }
git add .
git commit -m "ios-miatoll joyeuse test" | Out-Null
git remote remove origin 2>$null
git remote add origin $url
git push -u origin main
if ($LASTEXITCODE -eq 0) {
    Write-Host "`nPushed. On GitHub open the repo > Actions > xnu > Run workflow." -ForegroundColor Green
} else {
    Write-Host "`nPush failed. If asked for a password, use a Personal Access Token (Settings > Developer settings)." -ForegroundColor Yellow
}
