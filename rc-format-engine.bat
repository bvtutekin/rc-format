@echo off
chcp 65001 >nul
setlocal DisableDelayedExpansion

:: ============================================================================
:: RC-Format Engine - Ultra-Lightweight Image Converter / Resizer / EXIF Stripper
:: Usage:
::   rc-format-engine.bat <ACTION> <INPUT_FILE> [EXTRA_PARAM]
::
:: Actions:
::   to_png         -> Convert to PNG (keep metadata)
::   to_jpg         -> Convert to JPG (keep metadata)
::   to_png_clean   -> Convert to PNG + strip EXIF/metadata
::   to_jpg_clean   -> Convert to JPG + strip EXIF/metadata
::   to_webp        -> Convert to WebP
::   resize_1920    -> Resize max width 1920px (no upscale, keep format or jpg/png)
::   resize_1280    -> Resize max width 1280px (no upscale)
::   resize_50      -> Resize to 50%%
::   resize_custom  -> Resize max width to EXTRA_PARAM px
::   strip_exif     -> Strip EXIF/metadata (same format, or PNG/JPG if HEIC/AVIF)
:: ============================================================================

set "ACTION=%~1"
set "INPUT=%~2"
set "EXTRA=%~3"

if "%ACTION%"=="" exit /b 1
if "%INPUT%"=="" exit /b 1
if not exist "%INPUT%" exit /b 1

set "SCRIPT_DIR=%~dp0"
set "CONFIG_FILE=%SCRIPT_DIR%rc-format.ini"
set "LOG_FILE=%SCRIPT_DIR%rc-format.log"

:: Default settings
set "JPG_QUALITY=92"
set "WEBP_QUALITY=88"
set "OVERWRITE=0"
set "LANG=TR"

:: Load settings from rc-format.ini if present
if exist "%CONFIG_FILE%" (
    for /f "usebackq tokens=1,2 delims==" %%A in ("%CONFIG_FILE%") do (
        if /i "%%A"=="JPG_QUALITY" set "JPG_QUALITY=%%B"
        if /i "%%A"=="WEBP_QUALITY" set "WEBP_QUALITY=%%B"
        if /i "%%A"=="OVERWRITE" set "OVERWRITE=%%B"
        if /i "%%A"=="LANG" set "LANG=%%B"
    )
)

:: Parse input path components
for %%F in ("%INPUT%") do (
    set "IN_DIR=%%~dpF"
    set "IN_NAME=%%~nF"
    set "IN_EXT=%%~xF"
)

:: Determine target extension, suffix, EXIF stripping, and resize mode
set "OUT_EXT="
set "SUFFIX="
set "STRIP_EXIF=0"
set "RESIZE_MODE="
set "RESIZE_VAL="

if /i "%ACTION%"=="to_png" (
    set "OUT_EXT=.png"
) else if /i "%ACTION%"=="to_jpg" (
    set "OUT_EXT=.jpg"
) else if /i "%ACTION%"=="to_png_clean" (
    set "OUT_EXT=.png"
    set "STRIP_EXIF=1"
) else if /i "%ACTION%"=="to_jpg_clean" (
    set "OUT_EXT=.jpg"
    set "STRIP_EXIF=1"
) else if /i "%ACTION%"=="to_webp" (
    set "OUT_EXT=.webp"
) else if /i "%ACTION%"=="resize_1920" (
    set "OUT_EXT=%IN_EXT%"
    set "SUFFIX=_1920px"
    set "RESIZE_MODE=width"
    set "RESIZE_VAL=1920"
) else if /i "%ACTION%"=="resize_1280" (
    set "OUT_EXT=%IN_EXT%"
    set "SUFFIX=_1280px"
    set "RESIZE_MODE=width"
    set "RESIZE_VAL=1280"
) else if /i "%ACTION%"=="resize_50" (
    set "OUT_EXT=%IN_EXT%"
    set "SUFFIX=_50pct"
    set "RESIZE_MODE=percent"
    set "RESIZE_VAL=50"
) else if /i "%ACTION%"=="resize_custom" (
    set "OUT_EXT=%IN_EXT%"
    set "SUFFIX=_%EXTRA%px"
    set "RESIZE_MODE=width"
    set "RESIZE_VAL=%EXTRA%"
) else if /i "%ACTION%"=="strip_exif" (
    set "OUT_EXT=%IN_EXT%"
    set "SUFFIX=_noexif"
    set "STRIP_EXIF=1"
) else (
    exit /b 1
)

:: If resizing or stripping EXIF on HEIC/HEIF/AVIF, output as JPG for universal compatibility
if /i "%OUT_EXT%"==".heic" set "OUT_EXT=.jpg"
if /i "%OUT_EXT%"==".heif" set "OUT_EXT=.jpg"
if /i "%OUT_EXT%"==".avif" set "OUT_EXT=.jpg"

:: Build output path (avoid overwriting existing files unless OVERWRITE=1)
set "OUT_PATH=%IN_DIR%%IN_NAME%%SUFFIX%%OUT_EXT%"
if "%OVERWRITE%"=="0" (
    if /i "%OUT_PATH%"=="%INPUT%" (
        set "OUT_PATH=%IN_DIR%%IN_NAME%%SUFFIX%_converted%OUT_EXT%"
    )
    if exist "%OUT_PATH%" (
        set "IDX=1"
        call :FindUniqueName
    )
)

:: Detect available backend: 1) ImageMagick  2) FFmpeg  3) Python (Pillow)
set "ENGINE="
where magick >nul 2>&1 && set "ENGINE=magick"
if not defined ENGINE (
    where ffmpeg >nul 2>&1 && set "ENGINE=ffmpeg"
)
if not defined ENGINE (
    where python >nul 2>&1 && set "ENGINE=python"
)
if not defined ENGINE (
    where py >nul 2>&1 && set "ENGINE=py"
)

if not defined ENGINE (
    if /i "%LANG%"=="EN" (
        call :LogError "No image processing engine found. Please open RC-Format-EN.bat and install ImageMagick or FFmpeg."
    ) else (
        call :LogError "Hicbir gorsel isleme motoru bulunamadi. Lutfen RC-Format-TR.bat dosyasini acip ImageMagick veya FFmpeg kurun."
    )
    exit /b 2
)

:: Execute conversion with selected engine
if "%ENGINE%"=="magick" goto :RunMagick
if "%ENGINE%"=="ffmpeg" goto :RunFFmpeg
if "%ENGINE%"=="python" goto :RunPython
if "%ENGINE%"=="py" goto :RunPython

exit /b 1

:: ============================================================================
:: ENGINE 1: ImageMagick (Best for WebP, AVIF, HEIC, PNG, JPG + EXIF + Resize)
:: ============================================================================
:RunMagick
set "IM_RESIZE="
set "IM_STRIP="
set "IM_FMT="

if "%RESIZE_MODE%"=="width" set IM_RESIZE=-resize "%RESIZE_VAL%x>"
if "%RESIZE_MODE%"=="percent" set IM_RESIZE=-resize %RESIZE_VAL%%%
if "%STRIP_EXIF%"=="1" set "IM_STRIP=-strip"

if /i "%OUT_EXT%"==".jpg" set "IM_FMT=-background white -alpha remove -alpha off -quality %JPG_QUALITY%"
if /i "%OUT_EXT%"==".jpeg" set "IM_FMT=-background white -alpha remove -alpha off -quality %JPG_QUALITY%"
if /i "%OUT_EXT%"==".webp" set "IM_FMT=-quality %WEBP_QUALITY%"

magick "%INPUT%" -auto-orient %IM_RESIZE% %IM_STRIP% %IM_FMT% "%OUT_PATH%" 2>>"%LOG_FILE%"
if errorlevel 1 (
    if /i "%LANG%"=="EN" (
        call :LogError "ImageMagick conversion error: %IN_NAME%%IN_EXT%"
    ) else (
        call :LogError "ImageMagick donusturme hatasi: %IN_NAME%%IN_EXT%"
    )
    exit /b 3
)
exit /b 0

:: ============================================================================
:: ENGINE 2: FFmpeg (Great for WebP, AVIF, PNG, JPG; limited HEIC support)
:: ============================================================================
:RunFFmpeg
set "FF_VF="
set "FF_META="
set "FF_QUAL="

if "%RESIZE_MODE%"=="width" set FF_VF=-vf "scale='min(%RESIZE_VAL%,iw)':-2"
if "%RESIZE_MODE%"=="percent" set FF_VF=-vf "scale=trunc(iw/2/2)*2:trunc(ih/2/2)*2"
if "%STRIP_EXIF%"=="1" set "FF_META=-map_metadata -1"

if /i "%OUT_EXT%"==".jpg" set "FF_QUAL=-q:v 2"
if /i "%OUT_EXT%"==".jpeg" set "FF_QUAL=-q:v 2"
if /i "%OUT_EXT%"==".webp" set "FF_QUAL=-quality %WEBP_QUALITY%"

ffmpeg -y -loglevel error -i "%INPUT%" %FF_VF% %FF_META% %FF_QUAL% "%OUT_PATH%" 2>>"%LOG_FILE%"
if errorlevel 1 (
    if /i "%IN_EXT%"==".heic" (
        if /i "%LANG%"=="EN" (
            call :LogError "FFmpeg could not decode this HEIC file. Installing ImageMagick via RC-Format-EN.bat is recommended for HEIC."
        ) else (
            call :LogError "FFmpeg bu HEIC dosyasini acamadi. HEIC icin RC-Format-TR.bat uzerinden ImageMagick kurmaniz onerilir."
        )
    ) else (
        if /i "%LANG%"=="EN" (
            call :LogError "FFmpeg conversion error: %IN_NAME%%IN_EXT%"
        ) else (
            call :LogError "FFmpeg donusturme hatasi: %IN_NAME%%IN_EXT%"
        )
    )
    exit /b 3
)
exit /b 0

:: ============================================================================
:: ENGINE 3: Python (Pillow + optional pillow-heif)
:: ============================================================================
:RunPython
%ENGINE% -c "exec('import sys, importlib.util\nfrom PIL import Image, ImageOps\nif importlib.util.find_spec(\"pillow_heif\"):\n    __import__(\"pillow_heif\").register_heif_opener()\ninp, out, mode, val, strip, jq, wq = sys.argv[1:8]\nimg = ImageOps.exif_transpose(Image.open(inp))\nif mode == \"width\":\n    w = int(val)\n    if img.width > w:\n        img = img.resize((w, max(1, int(img.height * w / img.width))), Image.Resampling.LANCZOS)\nelif mode == \"percent\":\n    p = int(val) / 100.0\n    img = img.resize((max(1, int(img.width * p)), max(1, int(img.height * p))), Image.Resampling.LANCZOS)\next = out.lower().rsplit(\".\", 1)[-1]\nif ext in (\"jpg\", \"jpeg\"):\n    if img.mode in (\"RGBA\", \"LA\", \"P\"):\n        bg = Image.new(\"RGB\", img.size, (255, 255, 255))\n        rgba = img.convert(\"RGBA\")\n        bg.paste(rgba, mask=rgba.split()[3])\n        img = bg\n    else:\n        img = img.convert(\"RGB\")\nkw = {}\nif ext in (\"jpg\", \"jpeg\"):\n    kw[\"quality\"] = int(jq)\n    kw[\"optimize\"] = True\nelif ext == \"webp\":\n    kw[\"quality\"] = int(wq)\nif strip == \"0\" and \"exif\" in img.info:\n    kw[\"exif\"] = img.info[\"exif\"]\nimg.save(out, **kw)\n')" "%INPUT%" "%OUT_PATH%" "%RESIZE_MODE%" "%RESIZE_VAL%" "%STRIP_EXIF%" "%JPG_QUALITY%" "%WEBP_QUALITY%" 2>>"%LOG_FILE%"

if errorlevel 1 (
    if /i "%LANG%"=="EN" (
        call :LogError "Python/Pillow conversion error: %IN_NAME%%IN_EXT% (Pillow or pillow-heif may be missing)."
    ) else (
        call :LogError "Python/Pillow donusturme hatasi: %IN_NAME%%IN_EXT% (Pillow veya pillow-heif eksik olabilir)."
    )
    exit /b 3
)
exit /b 0

:: ============================================================================
:: Helpers
:: ============================================================================
:FindUniqueName
set "CANDIDATE=%IN_DIR%%IN_NAME%%SUFFIX%_%IDX%%OUT_EXT%"
if exist "%CANDIDATE%" (
    set /a IDX+=1
    goto :FindUniqueName
)
set "OUT_PATH=%CANDIDATE%"
exit /b 0

:LogError
echo [%date% %time%] %~1 >> "%LOG_FILE%"
set "ERR_TITLE=RC-Format Hata"
if /i "%LANG%"=="EN" set "ERR_TITLE=RC-Format Error"
powershell -NoProfile -WindowStyle Hidden -Command "Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show('%~1', '%ERR_TITLE%', 'OK', 'Warning')" >nul 2>&1
exit /b 0
