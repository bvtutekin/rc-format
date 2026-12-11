# RC-Format — Sağ Tık Anında Format Dönüştürücü (WebP / AVIF / HEIC → PNG / JPG)

[English](README.md) | **Türkçe**

Windows sağ tık menüsüne entegre çalışan, ayrı bir program açmadan (sessiz) çalışan ultra hafif `.bat` tabanlı görsel dönüştürücü, EXIF temizleyici ve toplu boyutlandırıcı. Yönetici izni gerektirmez ve siyah komut istemi penceresi açıp kapatmaz.

## Özellikler

- **Tek Tıkla Format Dönüştürme:** `.webp`, `.avif`, `.heic`, `.heif`, `.png`, `.jpg`, `.jpeg`, `.jfif`, `.bmp`, `.gif`, `.tif`, `.tiff` dosyalarını anında **PNG**, **JPG** veya **WebP** formatına dönüştürür.
- **Tamamen Sessiz Çalışma:** Arka planda `silent_run.vbs` ile çalışır; dönüşüm sırasında siyah CMD penceresi görünmez.
- **Yönetici İzni Gerektirmez:** Sağ tık menüsünü `HKCU\Software\Classes` altına kurar ve tek tıkla iz bırakmadan kaldırılabilir.
- **Gizlilik / EXIF Temizleme:** Fotoğraflardaki konum (GPS), kamera modeli ve tarih meta verilerini temizler; dikey iPhone `.heic` fotoğraflarının yönünü otomatik korur.
- **Toplu İşlem & Boyutlandırma:** Birden fazla görseli seçip sağ tıkla aynı anda dönüştürebilir veya boyutlandırabilirsiniz (`1920px`, `1280px`, `%50`). Özel piksel genişliği için dosya/klasörleri doğrudan `RC-Format-TR.bat` üzerine sürükleyip bırakabilirsiniz.
- **Akıllı Motor Seçimi:** Sistemde kurulu olana göre sırayla **ImageMagick** → **FFmpeg** → **Python (Pillow + pillow-heif)** motorlarını otomatik seçer.
- **Güvenli Çıktı:** Varsayılan olarak (`OVERWRITE=0`) mevcut dosyaların üzerine yazmaz; şeffaf görselleri JPG'ye çevirirken arka planı otomatik beyaza düzleştirir.

## Sağ Tık Menüsü (`RC-Format Dönüştür`)

- `PNG'ye Dönüştür`
- `JPG'ye Dönüştür`
- `PNG'ye Dönüştür (EXIF Temizle)`
- `JPG'ye Dönüştür (EXIF Temizle)`
- `WebP'ye Dönüştür`
- `Boyutlandır: 1920px (Full HD)` *(yalnızca 1920px'den büyükse küçültür, küçük görseli büyütmez)*
- `Boyutlandır: 1280px (HD)`
- `Boyutlandır: %50 Küçült`
- `Sadece EXIF Verisini Temizle`

## Hızlı Kurulum

1. `RC-Format` klasörünü silmeyeceğiniz sabit bir yere koyun (ör. `C:\Tools\RC-Format`).
2. **`RC-Format-TR.bat`** dosyasına çift tıklayın (İngilizce menü için **`RC-Format-EN.bat`**).
3. Sistemde görsel motoru yüklü değilse **`[3]`** ile tek tıkla **ImageMagick** (WebP + AVIF + iPhone HEIC tam desteği için önerilen), **FFmpeg** veya **Python Pillow** kurun.
4. **`[1]`** seçeneğiyle sağ tık menüsünü kurun.

> **Windows 11 Notu:** Sağ tık menüsünde doğrudan görmek için görsel üzerinde **`Shift + Sağ Tık`** yapın veya *"Daha fazla seçenek göster"* menüsünü açın. **`RC-Format Dönüştür`** alt menüsü orada görünecektir.

### Komut Satırı Kısayolları

```bat
RC-Format-TR.bat --install
RC-Format-TR.bat --uninstall
```

## Desteklenen Motorlar

| Öncelik | Motor | WebP | AVIF | iPhone HEIC | Not |
| :---: | :--- | :---: | :---: | :---: | :--- |
| **1** | **ImageMagick (`magick`)** | Tam | Tam | Tam | Önerilen — yerleşik `libheif`, `libavif`, `libwebp` |
| **2** | **FFmpeg (`ffmpeg`)** | Tam | Tam | Kısıtlı | Hafif ve hızlı medya motoru |
| **3** | **Python (`Pillow`)** | Tam | Tam* | `pillow-heif` ile | Python zaten kuruluysa ideal yedek motor |

## Dosyalar

| Dosya | Açıklama |
| :--- | :--- |
| `RC-Format-TR.bat` | Türkçe kurulum/kaldırma menüsü, motor kurucu, ayarlar ve sürükle-bırak toplu dönüştürücü |
| `RC-Format-EN.bat` | İngilizce kurulum/kaldırma menüsü, motor kurucu, ayarlar ve sürükle-bırak toplu dönüştürücü |
| `rc-format-engine.bat` | Ortak dönüştürme, EXIF temizleme ve boyutlandırma motoru |
| `silent_run.vbs` | Komut istemi penceresini gizleyen sessiz başlatıcı |
| `rc-format.ini` | İlk çalıştırmada oluşan ayar dosyası (`JPG_QUALITY`, `WEBP_QUALITY`, `OVERWRITE`, `LANG`) |

## Kaldırma

**`RC-Format-TR.bat`** dosyasını açıp **`[2] Sağ Tık Menüsünü Kaldır`** seçeneğini seçmeniz (veya `RC-Format-TR.bat --uninstall` çalıştırmanız) yeterlidir; tüm kayıt defteri girdileri tamamen silinir.
