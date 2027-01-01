# VideoAI Downloader for Windows

A Windows desktop workspace for saving videos, extracting audio and downloading selected playlist entries through **yt-dlp**, with a persistent queue and explicit transfer controls.

**2.1.1 · Windows 10/11 · x64 · MIT**

[Download Windows Setup](https://github.com/EhosanurRahmanRomi/video-downloader-secured_version_windows/releases/download/v2.1.1/VideoAI-Downloader-2.1.1-x64-Setup.exe) · [Release notes](https://github.com/EhosanurRahmanRomi/video-downloader-secured_version_windows/releases/tag/v2.1.1) · [macOS edition](https://github.com/EhosanurRahmanRomi/videoai-downloader_macos)

![VideoAI Downloader 2.1.1 showing the new download screen and available quality options with stream sizes](docs/images/videoai-2.1.1-quality.png)

Screenshots were captured in the Windows 2.1.1 app with sample jobs. [Download queue](docs/images/videoai-2.1.1-queue.png) · [Performance settings](docs/images/videoai-2.1.1-performance.png)

## Choose the download. Control the queue.

| Playlist control | Transfer control | Output options |
|---|---|---|
| Inspect titles, thumbnails, creators and durations | Separate simultaneous-video and DASH/HLS fragment controls | Quality preferences from 360p to 4K |
| Search and select exactly what to save | Optional aria2 connections for direct HTTP/FTP media | Automatic format fallbacks and audio extraction |
| Select all, clear or invert; incrementally render larger lists | Pause, resume and retry with persistent queue/history | Metadata, thumbnails, subtitles and automatic captions |

Per-download archives, duplicate-job prevention and no-overwrite defaults protect existing work. Playlist jobs use one yt-dlp process rather than duplicate playlist-index workers. Advanced options include SponsorBlock where available and an explicit browser-cookie source for content your account can access.

Structured progress, redacted diagnostic logs, bundled-component checks and **Settings → Update yt-dlp** make failures easier to investigate. Actual quality and speed depend on the source and connection.

## Download and open

**Requirements:** Windows 10 or Windows 11, an x64 computer, an internet connection, and permission to download the requested media.

| Edition | Use it when | Release link |
|---|---|---|
| **Setup 2.1.1** | Install or upgrade with Start Menu and desktop shortcuts | [Windows x64 Setup](https://github.com/EhosanurRahmanRomi/video-downloader-secured_version_windows/releases/download/v2.1.1/VideoAI-Downloader-2.1.1-x64-Setup.exe) |
| **Portable 2.1.0** | Launch the previous portable build | [2.1.0 portable](https://github.com/EhosanurRahmanRomi/video-downloader-secured_version_windows/releases/download/v2.1.0/VideoAI-Downloader-2.1.0-x64-Portable.exe) |

Setup includes yt-dlp, Deno, FFmpeg and optional aria2 acceleration. To upgrade, close the app and run the new Setup. VideoAI keeps its settings, saved jobs and archives in per-user application data.

This community release is not Authenticode-signed, so Windows may show an unknown-publisher warning. Check the repository and file identity before opening it.

### Verify downloaded bytes

Compare the installer hash with the [published checksum](https://github.com/EhosanurRahmanRomi/video-downloader-secured_version_windows/releases/download/v2.1.1/SHA256SUMS.txt).

```text
6085400246131a4380316741974fff7333894435a7f52236ac2371a5c1cfa28f  VideoAI-Downloader-2.1.1-x64-Setup.exe
```

```powershell
Get-FileHash -Algorithm SHA256 .\VideoAI-Downloader-2.1.1-x64-Setup.exe
```

## Your first download

1. Paste a video or playlist link and analyze it.
2. Choose one item or select the desired playlist entries.
3. Choose video/audio format, maximum quality and an output directory.
4. Add the job and monitor the queue. Pause, resume or retry as needed.

Pause stops the process while preserving `.part` files; resume restarts with yt-dlp continuation enabled. Settings, queue/history and archives persist in per-user application data. Media and partial files use the chosen output directory. Interrupted jobs restore as paused, and completed files are not overwritten unless **Overwrite existing files** is enabled.

### Quality, queue and performance

After analyzing a single video, select one of the reported quality limits. VideoAI shows frame rate for higher-frame-rate streams and size when the source supplies it. A size marked **video only** excludes the audio stream. The selected quality caps the format choice, and final size can vary with audio and container. The Downloads view searches by title, format, or URL and keeps other cards in place while downloads update.

In **Settings → Download acceleration**, pick a preset or adjust the sliders, then select **Save settings**.

| Preset | Simultaneous videos | Segments per video | aria2 direct-file connections |
|---|---:|---:|---:|
| Steady | 1 | 2 | Off |
| Balanced | 2 | 8 | 4 |
| High concurrency | 3 | 16 | 8 |

Segment concurrency applies to segmented streams, and the direct-file setting applies when aria2 handles the transfer. On a local HLS test with simulated per-segment delay, two runs at each setting averaged 8.1 seconds with 2 concurrent fragments and 5.7 seconds with 16. Live YouTube speed remains unverified.

The format picker and performance controls were informed by [MeeTube Desktop](https://github.com/yashoncode/meetube-desktop) and the [MeeTube Android downloader](https://github.com/yashoncode/meetube). VideoAI uses its existing yt-dlp and FFmpeg pipeline for both.

### Troubleshoot YouTube downloads

The 2.1.1 Windows build includes Deno for yt-dlp's YouTube support. YouTube uses the built-in downloader, and aria2 remains available for eligible direct downloads from other sites. After upgrading, retry failed jobs from the queue. The first retry starts a fresh partial download in `.videoai-youtube` inside the output folder so yt-dlp can resume future transfers independently of old aria2 partials.

For HTTP 403, check for a yt-dlp update in Settings and retry from the original video URL. If YouTube asks for sign-in verification, open the original video in YouTube and complete the prompt there if one appears.

For older installations, turn off **Settings → Download acceleration → Use aria2 for direct files**, install [Deno](https://docs.deno.com/runtime/getting_started/installation/), and restart the app so it can find the runtime. Use **Update yt-dlp** in Settings if the component is out of date.

## Build from source

Install **Node.js 22 or newer**, then use PowerShell:

```powershell
npm ci
powershell -ExecutionPolicy Bypass -File scripts\fetch-tools.ps1
npm test
npm run dist:win
```

The fetcher prepares Windows tools and their component manifest. `dist:win` runs source checks/tests, packs the x64 app, creates the NSIS Setup wizard, builds the portable wrapper and verifies output headers/sizes and the checksum list. Outputs go to `release\`:

```text
VideoAI-Downloader-2.1.1-x64-Setup.exe
VideoAI-Downloader-2.1.1-x64-Portable.exe
SHA256SUMS.txt
```

NSIS must be installed or available in the electron-builder cache. Set `MAKENSIS_PATH` if the compiler cannot be found.

For local development after preparing the tools:

```powershell
npm start
npm run check
```

### Tests

```powershell
npm test
```

The 2.1.1 source passed all 38 automated tests. Windows smoke checks also verified an in-place upgrade, app launch and playable outputs from local native and aria2 transfers. YouTube asked for sign-in verification during an anonymous live check, so a full transfer from that link remains unverified.

The optional [integration fixture](scripts/integration-smoke.js) uses generated media and a local HTTP server. Its current script expects a **Unix developer environment** with `.devtools/yt-dlp`, FFmpeg/FFprobe and configured Unix paths; it is not an out-of-box Windows test despite its presence in this shared source history.

## Architecture

```mermaid
flowchart LR
    UI[Electron interface] --> Bridge[Narrow preload API]
    Bridge --> Main[Validated main-process actions]
    Main --> Queue[Persistent download queue]
    Queue --> Runner[Argument-array process runner]
    Runner --> Tools[yt-dlp / Deno / FFmpeg / optional aria2]
    Tools --> Files[Selected output folder]
    Tools --> Status[Progress and redacted logs]
    Status --> UI
```

| Source | Responsibility |
|---|---|
| [src/main.js](src/main.js) | Electron lifecycle, native dialogs and IPC boundary |
| [src/preload.js](src/preload.js) | Narrow renderer API |
| [src/core](src/core) | Validation, arguments, queue/process management, inspection, persistence and tool integrity |
| [src/renderer](src/renderer) | Desktop interface |
| [fetch-tools.ps1](scripts/fetch-tools.ps1) | Windows toolchain and manifest generation |
| [build-installer.js](scripts/build-installer.js) | NSIS Setup generation |
| [verify-release.js](scripts/verify-release.js) | Release header/size checks and SHA-256 output |
| [test](test) | Deterministic source tests with process doubles |

## Security, reliability and permitted use

The renderer is sandboxed and context-isolated, Node integration is disabled, and the shell has a restrictive Content Security Policy. Media execution stays in the main process and uses **argument arrays with `shell: false`**. These boundaries do not certify every website or output.

Browser cookies are optional; use them only for content your own signed-in account may access. Never post cookie files, private URLs or unredacted account logs in an issue.

Website changes can affect individual extractors. Try **Settings → Update yt-dlp** before reporting a site-specific failure. More connections do not guarantee more speed: source limits, route, disk and ISP matter, and excessive concurrency can trigger rate limiting.

Only save content when the copyright owner or applicable law permits it. The app does not bypass DRM.

## Resources and license

- [Current Windows release](https://github.com/EhosanurRahmanRomi/video-downloader-secured_version_windows/releases/tag/v2.1.1)
- [Report an issue](https://github.com/EhosanurRahmanRomi/video-downloader-secured_version_windows/issues)
- [Apple Silicon macOS edition](https://github.com/EhosanurRahmanRomi/videoai-downloader_macos)
- [MIT license](LICENSE) — Copyright © 2026 VideoAI Downloader
- [Third-party notices](THIRD_PARTY_NOTICES.md) — yt-dlp, Deno, FFmpeg, aria2 and Electron
