@echo off
chcp 65001 >nul
setlocal DisableDelayedExpansion
title RC-Format (EN) - Instant Right-Click Image Converter

set "SCRIPT_DIR=%~dp0"
set "ENGINE_BAT=%SCRIPT_DIR%rc-format-engine.bat"
set "SILENT_VBS=%SCRIPT_DIR%silent_run.vbs"
set "CONFIG_FILE=%SCRIPT_DIR%rc-format.ini"

:: Create default rc-format.ini if missing
if not exist "%CONFIG_FILE%" (
    (
        echo JPG_QUALITY=92
        echo WEBP_QUALITY=88
        echo OVERWRITE=0
        echo LANG=EN
    ) > "%CONFIG_FILE%"
)

:: CLI shortcuts for scripted install/uninstall
if /i "%~1"=="--install" (
    set "CLI_MODE=1"
    goto :InstallMenu
)
if /i "%~1"=="--uninstall" (
    set "CLI_MODE=1"
    goto :UninstallMenu
)

:: If files or folders were dragged & dropped onto RC-Format-EN.bat, jump to batch mode
if not "%~1"=="" goto :DragDropMode

:MainMenu
cls
call :CheckEngines
echo ============================================================================
echo    RC-FORMAT (EN) ^| Instant Right-Click Image Converter (WebP / AVIF / HEIC)
echo ============================================================================
echo.
echo   Engine Status:
echo     [ImageMagick] : %STATUS_MAGICK%
echo     [FFmpeg]      : %STATUS_FFMPEG%
echo     [Python/PIL]  : %STATUS_PYTHON%
echo     Active Engine : %ACTIVE_ENGINE%
echo.
echo   Context Menu    : %STATUS_REG%
echo.
echo ----------------------------------------------------------------------------
echo   [1] Install Right-Click Menu (English - No Admin Required)
echo   [2] Uninstall Right-Click Menu
echo   [3] Install Image Engine (ImageMagick / FFmpeg / Python Pillow)
echo   [4] Batch Folder Converter / Custom Resizer
echo   [5] Settings (JPG Quality, Overwrite Mode)
echo   [0] Exit
echo ----------------------------------------------------------------------------
echo.
set "CHOICE="
set /p "CHOICE=Select an option (0-5): "

if "%CHOICE%"=="1" goto :InstallMenu
if "%CHOICE%"=="2" goto :UninstallMenu
if "%CHOICE%"=="3" goto :InstallEngineMenu
if "%CHOICE%"=="4" goto :BatchFolderMode
if "%CHOICE%"=="5" goto :SettingsMenu
if "%CHOICE%"=="0" exit /b 0
goto :MainMenu

:: ============================================================================
:: CHECK INSTALLED ENGINES & REGISTRY STATUS
:: ============================================================================
:CheckEngines
set "STATUS_MAGICK=Not installed"
set "STATUS_FFMPEG=Not installed"
set "STATUS_PYTHON=Not installed"
set "ACTIVE_ENGINE=NONE (Install an engine via [3] first)"
set "STATUS_REG=Not installed"

where magick >nul 2>&1
if not errorlevel 1 (
    set "STATUS_MAGICK=Ready (Full HEIC + AVIF + WebP support)"
    set "ACTIVE_ENGINE=ImageMagick"
)

where ffmpeg >nul 2>&1
if not errorlevel 1 (
    set "STATUS_FFMPEG=Ready (WebP + AVIF supported)"
    if "%ACTIVE_ENGINE:~0,4%"=="NONE" set "ACTIVE_ENGINE=FFmpeg"
)

where python >nul 2>&1
if not errorlevel 1 (
    python -c "import PIL" >nul 2>&1
    if not errorlevel 1 (
        set "STATUS_PYTHON=Ready (Pillow installed)"
        if "%ACTIVE_ENGINE:~0,4%"=="NONE" set "ACTIVE_ENGINE=Python (Pillow)"
    ) else (
        set "STATUS_PYTHON=Python found, Pillow missing"
    )
)

reg query "HKCU\Software\Classes\RCFormat.Menu" >nul 2>&1
if not errorlevel 1 set "STATUS_REG=Installed (Active)"
exit /b 0

:: ============================================================================
:: [1] INSTALL RIGHT-CLICK CONTEXT MENU (HKCU - NO ADMIN REQUIRED)
:: ============================================================================
:InstallMenu
cls
echo ============================================================================
echo   Installing English Right-Click Context Menu...
echo ============================================================================
echo.

if not exist "%ENGINE_BAT%" (
    echo [ERROR] rc-format-engine.bat not found!
    if defined CLI_MODE exit /b 1
    pause
    goto :MainMenu
)
if not exist "%SILENT_VBS%" (
    echo [ERROR] silent_run.vbs not found!
    if defined CLI_MODE exit /b 1
    pause
    goto :MainMenu
)

call :SetConfigLang EN

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$vbs = '%SILENT_VBS%';" ^
    "$eng = '%ENGINE_BAT%';" ^
    "$exts = @('.webp','.avif','.heic','.heif','.png','.jpg','.jpeg','.jfif','.bmp','.gif','.tif','.tiff');" ^
    "foreach ($ext in $exts) {" ^
    "  $base = 'HKCU:\Software\Classes\SystemFileAssociations\' + $ext + '\shell\RCFormat';" ^
    "  New-Item -Path $base -Force | Out-Null;" ^
    "  Set-ItemProperty -Path $base -Name 'MUIVerb' -Value 'RC-Format Convert';" ^
    "  Set-ItemProperty -Path $base -Name 'Icon' -Value 'imageres.dll,-72';" ^
    "  Set-ItemProperty -Path $base -Name 'ExtendedSubCommandsKey' -Value 'RCFormat.Menu';" ^
    "}" ^
    "$menuBase = 'HKCU:\Software\Classes\RCFormat.Menu\shell';" ^
    "if (Test-Path 'HKCU:\Software\Classes\RCFormat.Menu') { Remove-Item 'HKCU:\Software\Classes\RCFormat.Menu' -Recurse -Force }" ^
    "$items = @(" ^
    "  @{k='01_to_png';       t='Convert to PNG';                    a='to_png';       i='imageres.dll,-72';  sep=$false}," ^
    "  @{k='02_to_jpg';       t='Convert to JPG';                    a='to_jpg';       i='imageres.dll,-72';  sep=$false}," ^
    "  @{k='03_to_png_clean'; t='Convert to PNG (Strip EXIF)';       a='to_png_clean'; i='imageres.dll,-109'; sep=$false}," ^
    "  @{k='04_to_jpg_clean'; t='Convert to JPG (Strip EXIF)';       a='to_jpg_clean'; i='imageres.dll,-109'; sep=$false}," ^
    "  @{k='05_to_webp';      t='Convert to WebP';                   a='to_webp';      i='imageres.dll,-72';  sep=$false}," ^
    "  @{k='06_resize_1920';  t='Resize: 1920px (Full HD)';          a='resize_1920';  i='imageres.dll,-185'; sep=$true}," ^
    "  @{k='07_resize_1280';  t='Resize: 1280px (HD)';               a='resize_1280';  i='imageres.dll,-185'; sep=$false}," ^
    "  @{k='08_resize_50';    t='Resize: 50%% Scale';                a='resize_50';    i='imageres.dll,-185'; sep=$false}," ^
    "  @{k='09_strip_exif';   t='Strip EXIF Metadata Only';          a='strip_exif';   i='imageres.dll,-109'; sep=$true}" ^
    ");" ^
    "foreach ($it in $items) {" ^
    "  $p = $menuBase + '\' + $it.k;" ^
    "  New-Item -Path ($p + '\command') -Force | Out-Null;" ^
    "  Set-ItemProperty -Path $p -Name 'MUIVerb' -Value $it.t;" ^
    "  Set-ItemProperty -Path $p -Name 'Icon' -Value $it.i;" ^
    "  if ($it.sep) { New-ItemProperty -Path $p -Name 'CommandFlags' -Value 32 -PropertyType DWord -Force | Out-Null }" ^
    "  $cmd = 'wscript.exe //B //Nologo \"' + $vbs + '\" \"' + $eng + '\" ' + $it.a + ' \"%%1\"';" ^
    "  Set-ItemProperty -Path ($p + '\command') -Name '(Default)' -Value $cmd;" ^
    "}"

if errorlevel 1 (
    echo [ERROR] Failed to write registry keys.
) else (
    echo [OK] English right-click menu installed successfully!
    echo.
    echo   Note: On Windows 11, use Shift + Right-Click ^(or "Show more options"^)
    echo   to see the "RC-Format Convert" submenu.
    echo   You can select multiple images at once for instant batch conversion.
)
echo.
if defined CLI_MODE exit /b 0
pause
goto :MainMenu

:: ============================================================================
:: [2] UNINSTALL RIGHT-CLICK CONTEXT MENU
:: ============================================================================
:UninstallMenu
cls
echo ============================================================================
echo   Uninstalling Right-Click Context Menu...
echo ============================================================================
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$exts = @('.webp','.avif','.heic','.heif','.png','.jpg','.jpeg','.jfif','.bmp','.gif','.tif','.tiff');" ^
    "foreach ($ext in $exts) {" ^
    "  $p = 'HKCU:\Software\Classes\SystemFileAssociations\' + $ext + '\shell\RCFormat';" ^
    "  if (Test-Path $p) { Remove-Item $p -Recurse -Force }" ^
    "}" ^
    "if (Test-Path 'HKCU:\Software\Classes\RCFormat.Menu') { Remove-Item 'HKCU:\Software\Classes\RCFormat.Menu' -Recurse -Force }"

echo [OK] RC-Format right-click menu has been cleanly removed.
echo.
if defined CLI_MODE exit /b 0
pause
goto :MainMenu

:: ============================================================================
:: [3] INSTALL IMAGE ENGINE
:: ============================================================================
:InstallEngineMenu
cls
echo ============================================================================
echo   Install Image Processing Engine
echo ============================================================================
echo.
echo   [1] Install ImageMagick (RECOMMENDED - Full WebP, AVIF, and iPhone HEIC)
echo   [2] Install FFmpeg      (Lightweight media engine for WebP and AVIF)
echo   [3] Install Python Pillow + pillow-heif (via pip)
echo   [0] Back to Main Menu
echo.
set "ECHOICE="
set /p "ECHOICE=Select an option (0-3): "

if "%ECHOICE%"=="1" (
    echo.
    echo Installing ImageMagick via winget...
    winget install --id ImageMagick.ImageMagick -e --accept-source-agreements --accept-package-agreements
    echo.
    echo Once installed, reopen RC-Format-EN.bat to refresh PATH.
    pause
    goto :MainMenu
)
if "%ECHOICE%"=="2" (
    echo.
    echo Installing FFmpeg via winget...
    winget install --id Gyan.FFmpeg -e --accept-source-agreements --accept-package-agreements
    echo.
    echo Once installed, reopen RC-Format-EN.bat to refresh PATH.
    pause
    goto :MainMenu
)
if "%ECHOICE%"=="3" (
    echo.
    echo Installing Pillow and pillow-heif...
    python -m pip install --upgrade pillow pillow-heif
    pause
    goto :MainMenu
)
goto :MainMenu

:: ============================================================================
:: [4] INTERACTIVE BATCH FOLDER CONVERTER / CUSTOM RESIZER
:: ============================================================================
:BatchFolderMode
cls
echo ============================================================================
echo   Batch Folder Converter / Custom Resizer
echo ============================================================================
echo.
set "TARGET_DIR="
set /p "TARGET_DIR=Paste or drag a folder path containing images: "
set "TARGET_DIR=%TARGET_DIR:"=%"

if not exist "%TARGET_DIR%" (
    echo [ERROR] Folder not found!
    pause
    goto :MainMenu
)

call :AskBatchAction
if "%BATCH_ACTION%"=="" goto :MainMenu

echo.
echo Starting conversion...
set "COUNT=0"
for %%E in (webp avif heic heif png jpg jpeg jfif bmp tif tiff) do (
    for %%F in ("%TARGET_DIR%\*.%%E") do (
        if exist "%%~fF" (
            echo   Processing: %%~nxF
            call "%ENGINE_BAT%" %BATCH_ACTION% "%%~fF" %BATCH_EXTRA%
            set /a COUNT+=1
        )
    )
)
echo.
echo [OK] Processed %COUNT% file(s).
pause
goto :MainMenu

:: ============================================================================
:: DRAG & DROP BATCH MODE
:: ============================================================================
:DragDropMode
cls
echo ============================================================================
echo   RC-Format (EN) - Drag & Drop Batch Mode
echo ============================================================================
echo.
call :AskBatchAction
if "%BATCH_ACTION%"=="" exit /b 0

echo.
echo Starting conversion...
:DragLoop
if "%~1"=="" goto :DragDone
if exist "%~1\" (
    for %%E in (webp avif heic heif png jpg jpeg jfif bmp tif tiff) do (
        for %%F in ("%~1\*.%%E") do (
            if exist "%%~fF" (
                echo   Processing: %%~nxF
                call "%ENGINE_BAT%" %BATCH_ACTION% "%%~fF" %BATCH_EXTRA%
            )
        )
    )
) else (
    echo   Processing: %~nx1
    call "%ENGINE_BAT%" %BATCH_ACTION% "%~1" %BATCH_EXTRA%
)
shift
goto :DragLoop

:DragDone
echo.
echo [OK] All files processed!
pause
exit /b 0

:AskBatchAction
set "BATCH_ACTION="
set "BATCH_EXTRA="
echo.
echo   Choose an action:
echo     [1] Convert to PNG
echo     [2] Convert to JPG
echo     [3] Convert to PNG (Strip EXIF)
echo     [4] Convert to JPG (Strip EXIF)
echo     [5] Convert to WebP
echo     [6] Resize: 1920px (Full HD)
echo     [7] Resize: 1280px (HD)
echo     [8] Resize: 50%% Scale
echo     [9] Resize: Custom Width (px)
echo     [10] Strip EXIF Metadata Only
echo     [0] Cancel
echo.
set "ACT="
set /p "ACT=Choice (0-10): "
if "%ACT%"=="1" set "BATCH_ACTION=to_png"
if "%ACT%"=="2" set "BATCH_ACTION=to_jpg"
if "%ACT%"=="3" set "BATCH_ACTION=to_png_clean"
if "%ACT%"=="4" set "BATCH_ACTION=to_jpg_clean"
if "%ACT%"=="5" set "BATCH_ACTION=to_webp"
if "%ACT%"=="6" set "BATCH_ACTION=resize_1920"
if "%ACT%"=="7" set "BATCH_ACTION=resize_1280"
if "%ACT%"=="8" set "BATCH_ACTION=resize_50"
if "%ACT%"=="9" (
    set "BATCH_ACTION=resize_custom"
    set /p "BATCH_EXTRA=Max width in pixels (e.g. 1080): "
)
if "%ACT%"=="10" set "BATCH_ACTION=strip_exif"
exit /b 0

:: ============================================================================
:: [5] SETTINGS MENU
:: ============================================================================
:SettingsMenu
cls
set "JPG_QUALITY=92"
set "WEBP_QUALITY=88"
set "OVERWRITE=0"
for /f "usebackq tokens=1,2 delims==" %%A in ("%CONFIG_FILE%") do (
    if /i "%%A"=="JPG_QUALITY" set "JPG_QUALITY=%%B"
    if /i "%%A"=="WEBP_QUALITY" set "WEBP_QUALITY=%%B"
    if /i "%%A"=="OVERWRITE" set "OVERWRITE=%%B"
)

echo ============================================================================
echo   Settings (rc-format.ini)
echo ============================================================================
echo.
echo   Current JPG Quality (1-100)  : %JPG_QUALITY%
echo   Current WebP Quality (1-100) : %WEBP_QUALITY%
echo   Overwrite Existing Files (0=No/Safe, 1=Yes): %OVERWRITE%
echo.
set "NEW_JPG="
set /p "NEW_JPG=New JPG Quality [Enter to keep]: "
if not "%NEW_JPG%"=="" set "JPG_QUALITY=%NEW_JPG%"

set "NEW_WEBP="
set /p "NEW_WEBP=New WebP Quality [Enter to keep]: "
if not "%NEW_WEBP%"=="" set "WEBP_QUALITY=%NEW_WEBP%"

set "NEW_OVR="
set /p "NEW_OVR=Overwrite Existing (0 or 1) [Enter to keep]: "
if not "%NEW_OVR%"=="" set "OVERWRITE=%NEW_OVR%"

(
    echo JPG_QUALITY=%JPG_QUALITY%
    echo WEBP_QUALITY=%WEBP_QUALITY%
    echo OVERWRITE=%OVERWRITE%
    echo LANG=EN
) > "%CONFIG_FILE%"

echo.
echo [OK] Settings saved!
pause
goto :MainMenu

:SetConfigLang
set "JPG_QUALITY=92"
set "WEBP_QUALITY=88"
set "OVERWRITE=0"
if exist "%CONFIG_FILE%" (
    for /f "usebackq tokens=1,2 delims==" %%A in ("%CONFIG_FILE%") do (
        if /i "%%A"=="JPG_QUALITY" set "JPG_QUALITY=%%B"
        if /i "%%A"=="WEBP_QUALITY" set "WEBP_QUALITY=%%B"
        if /i "%%A"=="OVERWRITE" set "OVERWRITE=%%B"
    )
)
(
    echo JPG_QUALITY=%JPG_QUALITY%
    echo WEBP_QUALITY=%WEBP_QUALITY%
    echo OVERWRITE=%OVERWRITE%
    echo LANG=%~1
) > "%CONFIG_FILE%"
exit /b 0
