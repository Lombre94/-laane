# release.ps1 — Build, distribute via Firebase App Distribution, publish GitHub Release
#
# Usage:
#   .\release.ps1 -Version v1.0.0
#   .\release.ps1 -Version v1.0.1 -Notes "Correction de bugs"
#
# Required env var:
#   $env:GITHUB_TOKEN  — Personal Access Token with 'repo' scope (Contents: write)

param(
    [Parameter(Mandatory=$true)]
    [string]$Version,

    [string]$Notes = "Nouvelle version de l'application Laane"
)

$ErrorActionPreference = "Stop"

$FIREBASE_APP_ID = "1:795136637236:android:0e0eb1939db2ddebbc4d61"
$APK_PATH        = "build\app\outputs\flutter-apk\app-release.apk"
$TESTERS_FILE    = "testers.txt"
$GITHUB_REPO     = "Lombre94/laane"

# ── Guard ────────────────────────────────────────────────────────────────────
if (-not $env:GITHUB_TOKEN) {
    Write-Error "GITHUB_TOKEN manquant. Executez : `$env:GITHUB_TOKEN = 'ghp_...'"
    exit 1
}

# ── 1/3 — Flutter build ──────────────────────────────────────────────────────
Write-Host ""
Write-Host "=== 1/3  Build APK ($Version) ===" -ForegroundColor Cyan
flutter build apk --release
if ($LASTEXITCODE -ne 0) { Write-Error "Build Flutter echoue."; exit 1 }
Write-Host "APK genere : $APK_PATH" -ForegroundColor Green

# ── 2/3 — Firebase App Distribution ─────────────────────────────────────────
Write-Host ""
Write-Host "=== 2/3  Firebase App Distribution ===" -ForegroundColor Cyan
$releaseNotes = "$Notes - $Version"
# Utilise un tableau d'arguments pour eviter tout probleme de parsing
$fbArgs = @(
    "appdistribution:distribute", $APK_PATH,
    "--app", $FIREBASE_APP_ID,
    "--testers-file", $TESTERS_FILE,
    "--release-notes", $releaseNotes
)
& firebase @fbArgs
if ($LASTEXITCODE -ne 0) { Write-Error "Distribution Firebase echouee."; exit 1 }
Write-Host "Testeurs notifies par email." -ForegroundColor Green

# ── 3/3 — GitHub Release ─────────────────────────────────────────────────────
Write-Host ""
Write-Host "=== 3/3  GitHub Release ($GITHUB_REPO) ===" -ForegroundColor Cyan

$headers = @{
    "Authorization"        = "Bearer $env:GITHUB_TOKEN"
    "Accept"               = "application/vnd.github+json"
    "X-GitHub-Api-Version" = "2022-11-28"
}

# Creer la release
$releaseBody = @{
    tag_name   = $Version
    name       = "Laane $Version"
    body       = $Notes
    draft      = $false
    prerelease = $false
} | ConvertTo-Json -Depth 3

try {
    $release = Invoke-RestMethod `
        -Uri "https://api.github.com/repos/$GITHUB_REPO/releases" `
        -Method POST `
        -Headers $headers `
        -Body $releaseBody `
        -ContentType "application/json"
} catch {
    $status = $_.Exception.Response.StatusCode.value__
    if ($status -eq 404) {
        Write-Error "GitHub 404 : repo '$GITHUB_REPO' introuvable ou token sans permission 'Contents: write'."
    } elseif ($status -eq 422) {
        Write-Error "GitHub 422 : le tag '$Version' existe deja. Utilisez une version differente."
    } else {
        Write-Error "GitHub API erreur $status : $($_.Exception.Message)"
    }
    exit 1
}

# Uploader l'APK
$uploadBase = $release.upload_url -replace '\{.*\}', ''
$apkBytes   = [System.IO.File]::ReadAllBytes((Resolve-Path $APK_PATH))

Invoke-RestMethod `
    -Uri "${uploadBase}?name=app-release.apk&label=Laane-${Version}.apk" `
    -Method POST `
    -Headers $headers `
    -Body $apkBytes `
    -ContentType "application/vnd.android.package-archive" | Out-Null

# ── Resultat ──────────────────────────────────────────────────────────────────
$latestUrl = "https://github.com/$GITHUB_REPO/releases/latest/download/app-release.apk"

Write-Host ""
Write-Host "Release $Version publiee avec succes !" -ForegroundColor Green
Write-Host ""
Write-Host "  Lien permanent (derniere version) :" -ForegroundColor Yellow
Write-Host "  $latestUrl" -ForegroundColor Yellow
Write-Host ""
Write-Host "  Release GitHub :" -ForegroundColor Yellow
Write-Host "  $($release.html_url)" -ForegroundColor Yellow
