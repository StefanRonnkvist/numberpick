param(
    [int]$PatchIncrement = 1,
    [switch]$NoGit
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$pubspecPath = Join-Path $root 'pubspec.yaml'

if (-not (Test-Path $pubspecPath)) {
    throw "pubspec.yaml was not found at $pubspecPath"
}

$lines = Get-Content -Path $pubspecPath
$versionUpdated = $false
$msixUpdated = $false
$major = 0
$minor = 0
$patch = 0
$build = 0
$newPatch = 0

for ($i = 0; $i -lt $lines.Count; $i++) {
    $line = $lines[$i]

    if ($line -match '^version:\s*([0-9]+)\.([0-9]+)\.([0-9]+)\+([0-9]+)\s*$') {
        $major = [int]$Matches[1]
        $minor = [int]$Matches[2]
        $patch = [int]$Matches[3]
        $build = [int]$Matches[4] + 1
        $newPatch = $patch + $PatchIncrement
        $newVersion = "$major.$minor.$newPatch+$build"
        $lines[$i] = "version: $newVersion"
        $versionUpdated = $true
    }
    elseif ($line -match '^  msix_version:\s*([0-9]+)\.([0-9]+)\.([0-9]+)\.([0-9]+)\s*$') {
        # Microsoft Store requires the revision (4th) number to be 0.
        $newMsixVersion = "$major.$minor.$newPatch.0"
        if (-not $versionUpdated) {
            $newMsixVersion = "$major.$minor.$($patch + $PatchIncrement).0"
        }
        $lines[$i] = "  msix_version: $newMsixVersion"
        $msixUpdated = $true
    }
}

if (-not $versionUpdated) {
    throw "Could not find a Flutter version line in pubspec.yaml"
}

if (-not $msixUpdated) {
    # Microsoft Store requires the revision (4th) number to be 0.
    $newMsixVersion = "$major.$minor.$newPatch.0"
    $lines += "msix_config:"
    $lines += "  msix_version: $newMsixVersion"
}

Set-Content -Path $pubspecPath -Value ($lines -join [Environment]::NewLine)

# Keep the Dart appVersion constant in step with pubspec.yaml so the privacy
# policy tile and startup report can never show a stale version.
$metadataPath = Join-Path $root 'lib\core\app_metadata.dart'
if (Test-Path $metadataPath) {
    $metadataLines = Get-Content -Path $metadataPath
    $appVersionUpdated = $false

    for ($i = 0; $i -lt $metadataLines.Count; $i++) {
        if ($metadataLines[$i] -match "^(const String appVersion = ')[^']*(';)") {
            $metadataLines[$i] = "$($Matches[1])$newVersion$($Matches[2])"
            $appVersionUpdated = $true
        }
    }

    if (-not $appVersionUpdated) {
        throw "Could not find const String appVersion in lib/core/app_metadata.dart"
    }

    Set-Content -Path $metadataPath -Value ($metadataLines -join [Environment]::NewLine)
}

$androidPropsPath = Join-Path $root 'android/local.properties'
if (Test-Path $androidPropsPath) {
    $androidLines = Get-Content -Path $androidPropsPath
    $versionNameUpdated = $false
    $versionCodeUpdated = $false

    for ($i = 0; $i -lt $androidLines.Count; $i++) {
        if ($androidLines[$i] -match '^flutter.versionName=') {
            $androidLines[$i] = "flutter.versionName=$major.$minor.$newPatch"
            $versionNameUpdated = $true
        }
        elseif ($androidLines[$i] -match '^flutter.versionCode=') {
            $androidLines[$i] = "flutter.versionCode=$build"
            $versionCodeUpdated = $true
        }
    }

    if (-not $versionNameUpdated) {
        $androidLines += "flutter.versionName=$major.$minor.$newPatch"
    }

    if (-not $versionCodeUpdated) {
        $androidLines += "flutter.versionCode=$build"
    }

    Set-Content -Path $androidPropsPath -Value ($androidLines -join [Environment]::NewLine)
}

$androidVersionName = "$major.$minor.$newPatch"
$androidVersionCode = $build
$msixVersion = "$major.$minor.$newPatch.0"

Write-Host "Flutter version: $androidVersionName+$androidVersionCode"
Write-Host "app_metadata.dart appVersion: $newVersion"
Write-Host "Android versionName: $androidVersionName"
Write-Host "Android versionCode: $androidVersionCode"
Write-Host "MSIX version: $msixVersion"

if (-not $NoGit) {
    $gitRoot = git -C $root rev-parse --show-toplevel 2>$null
    if ($LASTEXITCODE -eq 0 -and $gitRoot) {
        # android/local.properties is git-ignored on purpose, so only stage files
        # that are actually tracked; otherwise `git add` fails with a path
        # specifier error and aborts the whole build task.
        $trackedFiles = @(
            'pubspec.yaml',
            'pubspec.lock',
            'android/local.properties',
            'lib/core/app_metadata.dart'
        ) | Where-Object {
            # git writes to stderr for untracked paths, which must not stop the
            # script; the exit code alone decides whether the file is tracked.
            $ErrorActionPreference = 'Continue'
            git -C $root ls-files --error-unmatch -- $_ 2>$null | Out-Null
            $LASTEXITCODE -eq 0
        }

        $gitStatus = git -C $root status --short -- $trackedFiles
        if ($gitStatus) {
            git -C $root add -- $trackedFiles
            if ($LASTEXITCODE -eq 0) {
                git -C $root commit -m "Bump app version to $major.$minor.$newPatch+$build" --no-verify
            }
        }
    }
}
