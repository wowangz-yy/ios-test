param(
    [Parameter(Mandatory = $true)][string]$RepoUrl,
    [string]$Branch = 'main'
)

$ErrorActionPreference = 'Stop'

$projectRoot = Join-Path $PSScriptRoot '..'
Set-Location (Resolve-Path $projectRoot).Path

if (-not (Test-Path '.git')) {
    Write-Host "==> git init"
    git init -b $Branch | Out-Null
}

git add .

$staged = git diff --cached --name-only
if ($staged) {
    git commit -m "Pangle iOS test app" | Out-Null
    Write-Host "==> committed $(($staged | Measure-Object).Count) files"
} else {
    Write-Host "==> nothing new to commit"
}

$remotes = git remote
if ($remotes -contains 'origin') {
    git remote set-url origin $RepoUrl
} else {
    Write-Host "==> adding remote origin"
    git remote add origin $RepoUrl
}

Write-Host "==> pushing to $RepoUrl ($Branch)"
git push -u origin $Branch

$web = $RepoUrl -replace '\.git$', ''
Write-Host ""
Write-Host "done. open the Actions page to watch the build:"
Write-Host "  $web/actions"
Write-Host "download the 'PangleTest-ipa' artifact once it turns green, unzip it to get PangleTest.ipa"
