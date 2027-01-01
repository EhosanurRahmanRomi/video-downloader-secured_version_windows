$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$BinDirectory = Join-Path $ProjectRoot "resources\toolchain"
$TemporaryDirectory = Join-Path ([System.IO.Path]::GetTempPath()) ("videoai-tools-" + [guid]::NewGuid())
New-Item -ItemType Directory -Force -Path $BinDirectory, $TemporaryDirectory | Out-Null

try {
    $YtDlpUrl = "https://github.com/yt-dlp/yt-dlp/releases/download/2026.12.12/yt-dlp.exe"
    $DenoUrl = "https://github.com/denoland/deno/releases/download/v2.9.10/deno-x86_64-pc-windows-msvc.zip"
    $FfmpegUrl = "https://github.com/yt-dlp/FFmpeg-Builds/releases/latest/download/ffmpeg-master-latest-win64-gpl-shared.zip"
    $AriaUrl = "https://github.com/aria2/aria2/releases/download/release-1.37.0/aria2-1.37.0-win-64bit-build1.zip"

    $YtDlpFile = Join-Path $TemporaryDirectory "yt-dlp.exe"
    $DenoArchive = Join-Path $TemporaryDirectory "deno.zip"
    Invoke-WebRequest -Uri $YtDlpUrl -OutFile $YtDlpFile
    Invoke-WebRequest -Uri $DenoUrl -OutFile $DenoArchive
    if ((Get-FileHash -LiteralPath $YtDlpFile).Hash -ne "4ECF269CF8D492DF9A1E5C8B52658A2B531BB18CB7739045229707FA3D8C76B6") {
        throw "yt-dlp download did not match the official SHA-256 digest."
    }
    if ((Get-FileHash -LiteralPath $DenoArchive).Hash -ne "A450F28DE01BCAD49005EB4A1963883E871C19A0A1F642292882E5D079F3482D") {
        throw "Deno download did not match the official SHA-256 digest."
    }
    Copy-Item -LiteralPath $YtDlpFile -Destination $BinDirectory -Force
    $DenoDirectory = Join-Path $TemporaryDirectory "deno"
    Expand-Archive -LiteralPath $DenoArchive -DestinationPath $DenoDirectory
    Copy-Item -LiteralPath (Join-Path $DenoDirectory "deno.exe") -Destination $BinDirectory -Force
    Invoke-WebRequest -Uri $FfmpegUrl -OutFile (Join-Path $TemporaryDirectory "ffmpeg.zip")
    Invoke-WebRequest -Uri $AriaUrl -OutFile (Join-Path $TemporaryDirectory "aria2.zip")

    Expand-Archive -Path (Join-Path $TemporaryDirectory "ffmpeg.zip") -DestinationPath (Join-Path $TemporaryDirectory "ffmpeg") -Force
    Expand-Archive -Path (Join-Path $TemporaryDirectory "aria2.zip") -DestinationPath (Join-Path $TemporaryDirectory "aria2") -Force

    Get-ChildItem (Join-Path $TemporaryDirectory "ffmpeg") -Recurse -File |
        Where-Object { $_.Directory.Name -eq "bin" -and $_.Extension -in ".exe", ".dll" -and $_.Name -ne "ffplay.exe" } |
        Copy-Item -Destination $BinDirectory -Force
    Get-ChildItem (Join-Path $TemporaryDirectory "aria2") -Recurse -Filter "aria2c.exe" |
        Select-Object -First 1 |
        Copy-Item -Destination $BinDirectory -Force

    $env:VIDEOAI_YTDLP_VERSION = (& (Join-Path $BinDirectory "yt-dlp.exe") --version | Select-Object -First 1).Trim()
    $env:VIDEOAI_DENO_VERSION = ((& (Join-Path $BinDirectory "deno.exe") --version | Select-Object -First 1) -split '\s+')[1]
    $env:VIDEOAI_FFMPEG_VERSION = ((& (Join-Path $BinDirectory "ffmpeg.exe") -version | Select-Object -First 1) -replace '^ffmpeg version\s+', '').Trim()
    $env:VIDEOAI_ARIA2_VERSION = (((& (Join-Path $BinDirectory "aria2c.exe") --version | Select-Object -First 1) -replace '^aria2 version\s+', '') -split '\s+')[0]).Trim()
    & node (Join-Path $PSScriptRoot "generate-tool-manifest.js")
}
finally {
    Remove-Item -Recurse -Force $TemporaryDirectory -ErrorAction SilentlyContinue
}
