<#
.SYNOPSIS
    Make sure Docker is running and the markitdown image exists and is current.

.DESCRIPTION
    Safe to call before every use. When the engine is up and the image matches
    the files in ../docker it returns in about a second. Otherwise it starts
    Docker Desktop and/or builds the image (the first build takes a few minutes).

.PARAMETER Rebuild
    Rebuild from scratch, pulling the base image and the newest markitdown.

.PARAMETER ExtraPip
    Extra pip packages to bake into the image, space separated, for example
    "markitdown-ocr". Remembered across calls: omit it to keep what the image
    has, pass "" to remove the extras.

.PARAMETER Version
    Pin markitdown to this version, for example "0.1.10". Remembered like ExtraPip.

.PARAMETER TimeoutSeconds
    How long to wait for the Docker engine to come up.
#>
param(
    [switch]$Rebuild,
    [string]$ExtraPip,
    [string]$Version,
    [int]$TimeoutSeconds = 240
)

$Image = 'markitdown-docker:latest'
$Prefix = 'markitdown-docker'
$Context = Join-Path (Split-Path $PSScriptRoot -Parent) 'docker'

function Fail([string]$Message, [int]$Code = 1) {
    [Console]::Error.WriteLine("ensure: $Message")
    exit $Code
}

function Test-Engine {
    docker info --format '{{.ServerVersion}}' > $null 2> $null
    return $LASTEXITCODE -eq 0
}

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Fail 'the docker command is not on PATH. Install Docker Desktop first.' 2
}
if (-not (Test-Path -LiteralPath (Join-Path $Context 'Dockerfile'))) {
    Fail "no Dockerfile in $Context" 2
}

# --- 1. Docker engine ---------------------------------------------------------
if (-not (Test-Engine)) {
    Write-Host 'Docker engine is not running, starting Docker Desktop...'
    $desktop = Join-Path $env:ProgramFiles 'Docker\Docker\Docker Desktop.exe'
    if ($env:OS -eq 'Windows_NT' -and (Test-Path -LiteralPath $desktop)) {
        Start-Process -FilePath $desktop
    }
    else {
        # Docker Desktop on macOS/Linux, or a non-default install location.
        docker desktop start --detach > $null 2> $null
    }
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while (-not (Test-Engine)) {
        if ((Get-Date) -gt $deadline) {
            Fail "the Docker engine did not come up within $TimeoutSeconds seconds. Start Docker manually and retry." 3
        }
        Start-Sleep -Seconds 3
    }
    Write-Host 'Docker engine is up.'
}

# --- 2. Is the image current? -------------------------------------------------
# Hash of the build context, so editing the Dockerfile or a helper triggers a rebuild.
$buffer = New-Object System.IO.MemoryStream
foreach ($file in (Get-ChildItem -LiteralPath $Context -File -Recurse | Sort-Object FullName)) {
    $relative = $file.FullName.Substring($Context.Length).TrimStart('\', '/').Replace('\', '/')
    $nameBytes = [System.Text.Encoding]::UTF8.GetBytes("$relative`n")
    $buffer.Write($nameBytes, 0, $nameBytes.Length)
    $bytes = [System.IO.File]::ReadAllBytes($file.FullName)
    $buffer.Write($bytes, 0, $bytes.Length)
}
$sha = [System.Security.Cryptography.SHA256]::Create()
$hash = -join ($sha.ComputeHash($buffer.ToArray()) | ForEach-Object { $_.ToString('x2') })

$labels = $null
$oldId = $null
$labelJson = docker image inspect $Image --format '{{json .Config.Labels}}' 2> $null
if ($LASTEXITCODE -eq 0) {
    $oldId = "$(docker image inspect $Image --format '{{.Id}}' 2> $null)".Trim()
    if ($labelJson -and "$labelJson".Trim() -ne 'null') { $labels = "$labelJson" | ConvertFrom-Json }
}

function Get-Label([string]$Name) {
    if ($null -eq $labels) { return '' }
    $value = $labels."$Prefix.$Name"
    if ($null -eq $value) { return '' }
    return [string]$value
}

# Options not passed on this call keep whatever the existing image was built with.
if (-not $PSBoundParameters.ContainsKey('ExtraPip')) { $ExtraPip = Get-Label 'extra-pip' }
if (-not $PSBoundParameters.ContainsKey('Version')) { $Version = Get-Label 'version-pin' }
$ExtraPip = "$ExtraPip".Trim()
$Version = "$Version".Trim()

$reason = $null
if ($null -eq $oldId) { $reason = 'image not built yet' }
elseif ($Rebuild) { $reason = 'rebuild requested' }
elseif ((Get-Label 'context-hash') -ne $hash) { $reason = 'skill files changed' }
elseif ((Get-Label 'extra-pip') -ne $ExtraPip) { $reason = 'extra packages changed' }
elseif ((Get-Label 'version-pin') -ne $Version) { $reason = 'pinned version changed' }

# --- 3. Build if needed -------------------------------------------------------
if ($reason) {
    Write-Host "Building $Image ($reason). This can take a few minutes when packages have to be downloaded..."
    $buildArgs = @(
        'build', '--progress', 'plain', '-t', $Image,
        '--build-arg', "MARKITDOWN_VERSION=$Version",
        '--build-arg', "EXTRA_PIP=$ExtraPip",
        '--label', "$Prefix.context-hash=$hash",
        '--label', "$Prefix.extra-pip=$ExtraPip",
        '--label', "$Prefix.version-pin=$Version"
    )
    if ($Rebuild) { $buildArgs += @('--pull', '--no-cache') }
    $buildArgs += $Context

    $log = Join-Path ([System.IO.Path]::GetTempPath()) 'markitdown-docker-build.log'
    & docker @buildArgs > $log 2>&1
    if ($LASTEXITCODE -ne 0) {
        Get-Content -LiteralPath $log -Tail 40 | ForEach-Object { [Console]::Error.WriteLine($_) }
        Fail "docker build failed. Full log: $log" 4
    }

    # Drop the image this one replaces, so rebuilds do not pile up gigabytes.
    $newId = "$(docker image inspect $Image --format '{{.Id}}' 2> $null)".Trim()
    if ($oldId -and $oldId -ne $newId) { docker image rm $oldId > $null 2> $null }

    $installed = "$(docker run --rm $Image markitdown --version 2> $null)".Trim()
    Write-Host "Built: $installed"
}

$suffix = ''
if ($ExtraPip) { $suffix = " (extra packages: $ExtraPip)" }
Write-Host "ready: $Image$suffix"
exit 0
