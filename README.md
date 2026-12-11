# RC-Format — Instant Right-Click Image Converter (WebP / AVIF / HEIC → PNG / JPG)

**English** | [Türkçe](README.tr.md)

Ultra-lightweight Windows right-click context menu image converter, EXIF metadata stripper, and batch resizer built with pure `.bat` scripts — no bloated GUI app, no admin privileges required, and zero flashing CMD windows.

## Features

- **1-Click Format Conversion:** Instantly convert `.webp`, `.avif`, `.heic`, `.heif`, `.png`, `.jpg`, `.jpeg`, `.jfif`, `.bmp`, `.gif`, `.tif`, `.tiff` into **PNG**, **JPG**, or **WebP**.
- **Completely Silent Execution:** Uses `silent_run.vbs` in the background so no black Command Prompt window flashes when converting files.
- **No Administrator Privileges Required:** Installs cleanly under `HKCU\Software\Classes` and can be removed in one click.
- **Privacy / EXIF Stripping:** Removes GPS location, camera model, and capture metadata while automatically preserving portrait photo orientation (including iPhone `.heic` photos).
- **Batch Conversion & Resizing:** Select multiple images in Windows Explorer and right-click to convert or resize all of them at once (`1920px`, `1280px`, `50%`), or drag-and-drop files/folders onto `RC-Format-EN.bat` for custom pixel widths.
- **Smart Auto-Detect Engine:** Automatically uses the best available backend in priority order: **ImageMagick** → **FFmpeg** → **Python (Pillow + pillow-heif)**.
- **Safe Non-Destructive Output:** By default (`OVERWRITE=0`), never overwrites existing files and automatically handles transparency (flattens onto white when exporting to JPG).

## Context Menu Actions (`RC-Format Convert`)

- `Convert to PNG`
- `Convert to JPG`
- `Convert to PNG (Strip EXIF)`
- `Convert to JPG (Strip EXIF)`
- `Convert to WebP`
- `Resize: 1920px (Full HD)` *(shrinks only if wider than 1920px; never upscales)*
- `Resize: 1280px (HD)`
- `Resize: 50% Scale`
- `Strip EXIF Metadata Only`

## Quick Start

1. Place the `RC-Format` folder in a permanent location (e.g., `C:\Tools\RC-Format`).
2. Double-click **`RC-Format-EN.bat`** (or **`RC-Format-TR.bat`** for Turkish).
3. If no image engine is installed yet, press **`[3]`** to install **ImageMagick** (recommended for full WebP + AVIF + iPhone HEIC support), **FFmpeg**, or **Python Pillow** in one click.
4. Press **`[1]`** to install the right-click context menu.

> **Windows 11 Tip:** Use **`Shift + Right-Click`** (or click *"Show more options"*) on any image file to access the **`RC-Format Convert`** submenu.

### CLI Shortcuts

```bat
RC-Format-EN.bat --install
RC-Format-EN.bat --uninstall
```

## Supported Engines

| Priority | Engine | WebP | AVIF | iPhone HEIC | Notes |
| :---: | :--- | :---: | :---: | :---: | :--- |
| **1** | **ImageMagick (`magick`)** | Full | Full | Full | Recommended — native `libheif`, `libavif`, `libwebp` |
| **2** | **FFmpeg (`ffmpeg`)** | Full | Full | Limited | Fast & lightweight media backend |
| **3** | **Python (`Pillow`)** | Full | Full* | With `pillow-heif` | Great fallback if Python is already installed |

## Files

| File | Description |
| :--- | :--- |
| `RC-Format-EN.bat` | English installer, uninstaller, engine setup, settings, and drag-and-drop batch tool |
| `RC-Format-TR.bat` | Turkish installer, uninstaller, engine setup, settings, and drag-and-drop batch tool |
| `rc-format-engine.bat` | Shared conversion, EXIF stripping, and resizing engine |
| `silent_run.vbs` | Invisible Windows Script Host launcher (prevents CMD window flash) |
| `rc-format.ini` | Configuration file (`JPG_QUALITY`, `WEBP_QUALITY`, `OVERWRITE`, `LANG`) created on first run |

## Uninstall

Open **`RC-Format-EN.bat`** and select **`[2] Uninstall Right-Click Menu`** (or run `RC-Format-EN.bat --uninstall`). All registry entries are cleanly removed.
