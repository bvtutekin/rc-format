@echo off
chcp 65001 >nul
setlocal DisableDelayedExpansion
title RC-Format (TR) - Sag Tik Aninda Format Donusturucu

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
        echo LANG=TR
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

:: If files or folders were dragged & dropped onto RC-Format-TR.bat, jump to batch mode
if not "%~1"=="" goto :DragDropMode

:MainMenu
cls
call :CheckEngines
echo ============================================================================
echo    RC-FORMAT (TR) ^| Sag Tik Aninda Gorsel Donusturucu (WebP / AVIF / HEIC)
echo ============================================================================
echo.
echo   Motor Durumu:
echo     [ImageMagick] : %STATUS_MAGICK%
echo     [FFmpeg]      : %STATUS_FFMPEG%
echo     [Python/PIL]  : %STATUS_PYTHON%
echo     Aktif Motor   : %ACTIVE_ENGINE%
echo.
echo   Sag Tik Menusu  : %STATUS_REG%
echo.
echo ----------------------------------------------------------------------------
echo   [1] Sag Tik Menusunu Kur (Turkce - Yonetici izni gerektirmez)
echo   [2] Sag Tik Menusunu Kaldir
echo   [3] Gorsel Motoru Kur (ImageMagick / FFmpeg / Python Pillow)
echo   [4] Toplu Klasor Donusturucu / Ozel Boyutlandirici
echo   [5] Ayarlar (JPG Kalitesi, Uzerine Yazma)
echo   [0] Cikis
echo ----------------------------------------------------------------------------
echo.
set "CHOICE="
set /p "CHOICE=Seciminiz (0-5): "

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
set "STATUS_MAGICK=Yuklu degil"
set "STATUS_FFMPEG=Yuklu degil"
set "STATUS_PYTHON=Yuklu degil"
set "ACTIVE_ENGINE=YOK (Once [3] ile bir motor kurun)"
set "STATUS_REG=Kurulu degil"

where magick >nul 2>&1
if not errorlevel 1 (
    set "STATUS_MAGICK=Hazir (HEIC + AVIF + WebP tam destek)"
    set "ACTIVE_ENGINE=ImageMagick"
)

where ffmpeg >nul 2>&1
if not errorlevel 1 (
    set "STATUS_FFMPEG=Hazir (WebP + AVIF destekli)"
    if "%ACTIVE_ENGINE:~0,3%"=="YOK" set "ACTIVE_ENGINE=FFmpeg"
)

where python >nul 2>&1
if not errorlevel 1 (
    python -c "import PIL" >nul 2>&1
    if not errorlevel 1 (
        set "STATUS_PYTHON=Hazir (Pillow yuklu)"
        if "%ACTIVE_ENGINE:~0,3%"=="YOK" set "ACTIVE_ENGINE=Python (Pillow)"
    ) else (
        set "STATUS_PYTHON=Python var, Pillow eksik"
    )
)

reg query "HKCU\Software\Classes\RCFormat.Menu" >nul 2>&1
if not errorlevel 1 set "STATUS_REG=Kurulu (Aktif)"
exit /b 0

:: ============================================================================
:: [1] INSTALL RIGHT-CLICK CONTEXT MENU (HKCU - NO ADMIN REQUIRED)
:: ============================================================================
:InstallMenu
cls
echo ============================================================================
echo   Turkce Sag Tik Menusu Kuruluyor...
echo ============================================================================
echo.

if not exist "%ENGINE_BAT%" (
    echo [HATA] rc-format-engine.bat bulunamadi!
    if defined CLI_MODE exit /b 1
    pause
    goto :MainMenu
)
if not exist "%SILENT_VBS%" (
    echo [HATA] silent_run.vbs bulunamadi!
    if defined CLI_MODE exit /b 1
    pause
    goto :MainMenu
)

call :SetConfigLang TR

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$vbs = '%SILENT_VBS%';" ^
    "$eng = '%ENGINE_BAT%';" ^
    "$exts = @('.webp','.avif','.heic','.heif','.png','.jpg','.jpeg','.jfif','.bmp','.gif','.tif','.tiff');" ^
    "foreach ($ext in $exts) {" ^
    "  $base = 'HKCU:\Software\Classes\SystemFileAssociations\' + $ext + '\shell\RCFormat';" ^
    "  New-Item -Path $base -Force | Out-Null;" ^
    "  Set-ItemProperty -Path $base -Name 'MUIVerb' -Value 'RC-Format Dönüştür';" ^
    "  Set-ItemProperty -Path $base -Name 'Icon' -Value 'imageres.dll,-72';" ^
    "  Set-ItemProperty -Path $base -Name 'ExtendedSubCommandsKey' -Value 'RCFormat.Menu';" ^
    "}" ^
    "$menuBase = 'HKCU:\Software\Classes\RCFormat.Menu\shell';" ^
    "if (Test-Path 'HKCU:\Software\Classes\RCFormat.Menu') { Remove-Item 'HKCU:\Software\Classes\RCFormat.Menu' -Recurse -Force }" ^
    "$items = @(" ^
    "  @{k='01_to_png';       t='PNG''ye Dönüştür';                     a='to_png';       i='imageres.dll,-72';  sep=$false}," ^
    "  @{k='02_to_jpg';       t='JPG''ye Dönüştür';                     a='to_jpg';       i='imageres.dll,-72';  sep=$false}," ^
    "  @{k='03_to_png_clean'; t='PNG''ye Dönüştür (EXIF Temizle)';      a='to_png_clean'; i='imageres.dll,-109'; sep=$false}," ^
    "  @{k='04_to_jpg_clean'; t='JPG''ye Dönüştür (EXIF Temizle)';      a='to_jpg_clean'; i='imageres.dll,-109'; sep=$false}," ^
    "  @{k='05_to_webp';      t='WebP''ye Dönüştür';                    a='to_webp';      i='imageres.dll,-72';  sep=$false}," ^
    "  @{k='06_resize_1920';  t='Boyutlandır: 1920px (Full HD)';        a='resize_1920';  i='imageres.dll,-185'; sep=$true}," ^
    "  @{k='07_resize_1280';  t='Boyutlandır: 1280px (HD)';             a='resize_1280';  i='imageres.dll,-185'; sep=$false}," ^
    "  @{k='08_resize_50';    t='Boyutlandır: %%50 Küçült';             a='resize_50';    i='imageres.dll,-185'; sep=$false}," ^
    "  @{k='09_strip_exif';   t='Sadece EXIF Verisini Temizle';         a='strip_exif';   i='imageres.dll,-109'; sep=$true}" ^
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
    echo [HATA] Kayit defteri yazilirken bir sorun olustu.
) else (
    echo [TAMAM] Turkce sag tik menusu basariyla kuruldu!
    echo.
    echo   Not: Windows 11 kullaniyorsaniz Shift + Sag Tik veya "Daha fazla
    echo   secenek goster" menusunde "RC-Format Donustur" gorunecektir.
    echo   Birden fazla gorseli secip tek tikla toplu donusturebilirsiniz.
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
echo   Sag Tik Menusu Kaldiriliyor...
echo ============================================================================
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$exts = @('.webp','.avif','.heic','.heif','.png','.jpg','.jpeg','.jfif','.bmp','.gif','.tif','.tiff');" ^
    "foreach ($ext in $exts) {" ^
    "  $p = 'HKCU:\Software\Classes\SystemFileAssociations\' + $ext + '\shell\RCFormat';" ^
    "  if (Test-Path $p) { Remove-Item $p -Recurse -Force }" ^
    "}" ^
    "if (Test-Path 'HKCU:\Software\Classes\RCFormat.Menu') { Remove-Item 'HKCU:\Software\Classes\RCFormat.Menu' -Recurse -Force }"

echo [TAMAM] RC-Format sag tik menusu kayit defterinden temizlendi.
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
echo   Gorsel Isleme Motoru Kurulumu
echo ============================================================================
echo.
echo   [1] ImageMagick Kur (ONERILEN - WebP, AVIF ve iPhone HEIC tam destek)
echo   [2] FFmpeg Kur      (WebP ve AVIF icin hafif medya motoru)
echo   [3] Python Pillow + pillow-heif Kur (pip ile)
echo   [0] Ana Menuye Don
echo.
set "ECHOICE="
set /p "ECHOICE=Seciminiz (0-3): "

if "%ECHOICE%"=="1" (
    echo.
    echo ImageMagick winget ile kuruluyor...
    winget install --id ImageMagick.ImageMagick -e --accept-source-agreements --accept-package-agreements
    echo.
    echo Kurulum bittiyse PATH guncellenmesi icin RC-Format-TR.bat dosyasini yeniden acin.
    pause
    goto :MainMenu
)
if "%ECHOICE%"=="2" (
    echo.
    echo FFmpeg winget ile kuruluyor...
    winget install --id Gyan.FFmpeg -e --accept-source-agreements --accept-package-agreements
    echo.
    echo Kurulum bittiyse PATH guncellenmesi icin RC-Format-TR.bat dosyasini yeniden acin.
    pause
    goto :MainMenu
)
if "%ECHOICE%"=="3" (
    echo.
    echo Pillow ve pillow-heif kuruluyor...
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
echo   Toplu Klasor Donusturucu / Ozel Boyutlandirici
echo ============================================================================
echo.
set "TARGET_DIR="
set /p "TARGET_DIR=Gorsellerin bulundugu klasor yolunu yapistirin (surukleyip birakabilirsiniz): "
set "TARGET_DIR=%TARGET_DIR:"=%"

if not exist "%TARGET_DIR%" (
    echo [HATA] Klasor bulunamadi!
    pause
    goto :MainMenu
)

call :AskBatchAction
if "%BATCH_ACTION%"=="" goto :MainMenu

echo.
echo Donusturme basliyor...
set "COUNT=0"
for %%E in (webp avif heic heif png jpg jpeg jfif bmp tif tiff) do (
    for %%F in ("%TARGET_DIR%\*.%%E") do (
        if exist "%%~fF" (
            echo   Isleniyor: %%~nxF
            call "%ENGINE_BAT%" %BATCH_ACTION% "%%~fF" %BATCH_EXTRA%
            set /a COUNT+=1
        )
    )
)
echo.
echo [TAMAM] Toplam %COUNT% dosya islendi.
pause
goto :MainMenu

:: ============================================================================
:: DRAG & DROP BATCH MODE
:: ============================================================================
:DragDropMode
cls
echo ============================================================================
echo   RC-Format (TR) - Surukle Birak Toplu Islem
echo ============================================================================
echo.
call :AskBatchAction
if "%BATCH_ACTION%"=="" exit /b 0

echo.
echo Donusturme basliyor...
:DragLoop
if "%~1"=="" goto :DragDone
if exist "%~1\" (
    for %%E in (webp avif heic heif png jpg jpeg jfif bmp tif tiff) do (
        for %%F in ("%~1\*.%%E") do (
            if exist "%%~fF" (
                echo   Isleniyor: %%~nxF
                call "%ENGINE_BAT%" %BATCH_ACTION% "%%~fF" %BATCH_EXTRA%
            )
        )
    )
) else (
    echo   Isleniyor: %~nx1
    call "%ENGINE_BAT%" %BATCH_ACTION% "%~1" %BATCH_EXTRA%
)
shift
goto :DragLoop

:DragDone
echo.
echo [TAMAM] Tum dosyalar islendi!
pause
exit /b 0

:AskBatchAction
set "BATCH_ACTION="
set "BATCH_EXTRA="
echo.
echo   Yapilacak islemi secin:
echo     [1] PNG'ye Donustur
echo     [2] JPG'ye Donustur
echo     [3] PNG'ye Donustur (EXIF Temizle)
echo     [4] JPG'ye Donustur (EXIF Temizle)
echo     [5] WebP'ye Donustur
echo     [6] Boyutlandir: 1920px (Full HD)
echo     [7] Boyutlandir: 1280px (HD)
echo     [8] Boyutlandir: %%50 Kucult
echo     [9] Boyutlandir: Ozel Genislik (px)
echo     [10] Sadece EXIF Verisini Temizle
echo     [0] Iptal
echo.
set "ACT="
set /p "ACT=Secim (0-10): "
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
    set /p "BATCH_EXTRA=Maksimum genislik (piksel, orn 1080): "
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
echo   Ayarlar (rc-format.ini)
echo ============================================================================
echo.
echo   Mevcut JPG Kalitesi (1-100) : %JPG_QUALITY%
echo   Mevcut WebP Kalitesi (1-100): %WEBP_QUALITY%
echo   Ayni Isimli Dosya Uzerine Yaz (0=Hayir/Guvenli, 1=Evet): %OVERWRITE%
echo.
set "NEW_JPG="
set /p "NEW_JPG=Yeni JPG Kalitesi [Enter = degistirme]: "
if not "%NEW_JPG%"=="" set "JPG_QUALITY=%NEW_JPG%"

set "NEW_WEBP="
set /p "NEW_WEBP=Yeni WebP Kalitesi [Enter = degistirme]: "
if not "%NEW_WEBP%"=="" set "WEBP_QUALITY=%NEW_WEBP%"

set "NEW_OVR="
set /p "NEW_OVR=Uzerine Yaz (0 veya 1) [Enter = degistirme]: "
if not "%NEW_OVR%"=="" set "OVERWRITE=%NEW_OVR%"

(
    echo JPG_QUALITY=%JPG_QUALITY%
    echo WEBP_QUALITY=%WEBP_QUALITY%
    echo OVERWRITE=%OVERWRITE%
    echo LANG=TR
) > "%CONFIG_FILE%"

echo.
echo [TAMAM] Ayarlar kaydedildi!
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
