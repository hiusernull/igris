# igris · Windows tasarımı: amaç, durum ve yol haritası

Son güncelleme: 14 Aralık 2026 · 27 commit · `igris style windows`

## 1. Amaç

igris, sway üzerinde dört masaüstü tasarımı sunan hafif bir kabuk: Windows, macOS, GNOME ve KDE. Hedefimiz, Windows tasarımı seçildiğinde Windows 11 kullanan birinin **hiçbir şey öğrenmeden** çalışabilmesi. Görev çubuğu, Başlat, hızlı ayarlar, bildirimler, pencere yönetimi, kısayollar, Ayarlar uygulaması ve sistem pencereleri hem görünüşte hem davranışta Windows gibi olmalı.

### Değişmeyen kurallar

- **Kendi tasarımımız.** Hazır tema, ikon paketi veya Microsoft varlığı indirmiyoruz. Windows logosu, Segoe UI, Windows sesleri ve imleçleri lisanslı olduğu için kullanılmıyor; aynı hissi kendimiz çiziyoruz.
- **Diller:** sistem mantığı Rust `igris` ikilisinde, arayüz QML'de. Bunların dışında yalnızca glsl, lua, css ve js var. QML içinde `sh -c` yok.
- **Hafiflik:** panel kapalıyken hiçbir şey çalışmamalı. Ağ taraması, pencere listesi ve istatistik gibi işler yalnızca panel açıkken yapılıyor.
- **Dört tasarım bir arada:** Windows'a eklenen her şey `Theme.fluent` ile ayrılıyor. macOS, GNOME ve KDE bozulmuyor.
- **Açık ve koyu mod** her yüzeyde çalışmalı. Saydamlık isteğe bağlı (Kişiselleştirme → Transparency effects, Panel opacity).
- **Fluent ölçüleri:** pencere ve açılır panellerde 8 px köşe, kontrollerde 4 px. Her panelde 1 px çizgi ve yumuşak gölge, akrilik dolgu. Görev çubuğu 48 px. Pencere ve terminal köşeleri hiçbir zaman keskin değil.

### Ölçülebilir hedefler

| Ölçüt | Şu an | Hedef |
| --- | --- | --- |
| Kabuk belleği (`qs`, yazılımla çizim, boşta) | ~212 MB RSS | < 160 MB |
| Boşta CPU | ~%0,3 | < %0,5 |
| Windows kullanıcısının bulamadığı temel işlev | aşağıdaki "Yok" satırları | 0 |
| Windows kısayollarıyla uyum | kısmi (bkz. §5) | Windows profili ile tam |

## 2. Şimdiye kadar yapılanlar

Kronolojik sırayla, hepsi yerel commit (push yok):

1. **Temel:** dört tasarımın çubukları (macOS menü çubuğu, GNOME üst çubuğu, KDE paneli), ortak arama ve başlatma, Launchpad, GNOME uygulama ızgarası ve Kickoff.
2. **Fluent geometri ve malzemeler:** köşe ölçüleri, akrilik, ince çizgi, gölge (`Shade`), Fluent düğme, anahtar ve kaydırıcı. Pencere kenarlığı sakinleştirildi.
3. **Hızlı ayarlar:** dokuz kutu (Wi-Fi, Bluetooth, mikrofon, enerji tasarrufu, gece ışığı, rahatsız etmeyin, koyu mod, uyanık kal, klavye), ok ile alt sayfalar, parlaklık ve ses kaydırıcıları, medya kartı, pil/alıntı/pano/ayarlar alt satırı. Görev çubuğunda ağ, ses ve pil tek düğmede toplandı.
4. **Bildirim merkezi ve takvim:** "Notifications" ve "Clear all", altta tarih başlıklı takvim.
5. **Wi-Fi, Bluetooth ve Ses sayfaları:** geri okuyla hızlı ayarlara dönüyor.
6. **Saydamlık:** isteğe bağlı, varsayılan opaklık %94.
7. **Başlat menüsü:** sabitlenenler, önerilenler; "All" altında Kategori, Izgara ve Liste görünümleri; arama metni; güç ve hesap menüleri.
8. **Widget panosu:** hava durumu, sistem, son dosyalar, takvim, çalan medya, haftalık hava.
9. **Snap düzenleri:** `Super+Z` ile altı düzen; arkada Rust tarafında `igris snap` var.
10. **Ayarlar uygulaması:** üç sütun, başlık çubuğu düğmeleri, "Find a setting" araması, Home, Network & internet, Bluetooth & devices ve Sound sayfaları; sağda hesap, bağlantılar ve kullanım sütunu.
11. **Pano geçmişi:** Windows'taki `Win+V` paneli gibi.
12. **Tepsi:** simgeler "^" düğmesinin arkasında.
13. **Görev çubuğu:**
    - Görev Görünümü düğmesi.
    - Uygulamaya göre gruplama ve çalışma göstergeleri.
    - Görev çubuğuna sabitleme.
    - Üzerine gelince pencere listesi.
    - Sağ tık menüsü (yeni pencere, sabitle veya kaldır, kapat).
    - Sağ kenarda "Masaüstünü göster" şeridi.
14. **Görev Görünümü ve Alt+Tab:**
    - `Super+Tab` ile pencere kartları ve masaüstü şeridi; kart sürükleyip başka masaüstüne bırakılabiliyor; "New desktop".
    - `Alt+Tab` son kullanım sırasıyla çalışıyor.
    - Rust tarafında `igris windows` var; küçük bir JSON okuyucuyla, bağımlılıksız.
15. **Ses ve parlaklık göstergesi:** küçük Fluent kutu.
16. **Bildirim balonları:** uygulama başlığı, kapatma düğmesi ve eşit genişlikte eylem düğmeleri.
17. **Kilit ekranı:** saatli perde, sonra profil resmi ve şifre kutusu.
18. **Emoji paneli (`Super+.`):** arama, kategoriler ve son kullanılanlar.
19. **Ekran alıntısı:** Snipping tarzı üst araç çubuğu; foto veya video, mod, gecikme.
20. **Yönetici izni:** Kullanıcı Hesabı Denetimi görünümünde.
21. **Oturum menüsü:** "Shut down" iletişim kutusu.
22. **README:** Windows bölümü ve kısayollar.

## 3. Bilinen sınırlar ve sorunlar

| Konu | Durum | Neden / çözüm yolu |
| --- | --- | --- |
| Canlı oturum eski sway'de | **Yeniden giriş gerekli** | swayfx 22:54'te kuruldu, oturum 21:17'de başladı. Bulanıklık, köşe, gölge ve yeni kısayollar yeniden girişten sonra gelir. |
| Pencere küçük resimleri (önizleme) | Yok | sway 1.12 toplevel yakalamayı destekliyor ama Quickshell 0.3.2'de `ScreencopyView` pencereyi "yakalanamaz" sayıyor. Quickshell güncellemesi beklenecek ya da Rust ile `ext-image-copy-capture` istemcisi yazılacak. |
| Küçült (minimize) | Yok | sway'de küçültme yok. Karar: küçült = scratchpad'e gönder. Görev çubuğundan geri getirme `[con_id] scratchpad show` ile yapılır. |
| Pencere başlık çubuğu düğmeleri | Yok | sway başlık çubuğuna düğme koymuyor. Seçenekler: başlıkları gizleyip uygulamaların kendi başlığına (CSD) izin vermek, ya da pencere üstünde açılan kendi başlık katmanımız. |
| Klavye düzeni "UN" görünüyor | Hata | Düzen adı okunamayınca "Unknown" kalıyor. Windows "TR / ENG" gibi iki satır gösteriyor. |
| Yazı tipi | Kısmi | Segoe UI Variable lisanslı, Selawik depolarda yok. Inter kullanılıyor. |
| İkonlar | Kısmi | Material Symbols kullanılıyor. Windows ikonları farklı; kendi ikon setimiz mi, açık lisanslı bir set mi, karar bekliyor. |
| Bellek | Yüksek | Yazılımla çizimde ~212 MB. Kapalı panellerin bellekten atılması ve resim önbellekleri incelenmeli. |
| Test güvenliği | Düzeltildi | Test betiği artık yalnızca gizli ekranda çalışıyor. Ses ve tema gibi sistem ayarına dokunan testler ayrı ortamda yapılmalı. |

## 4. Windows ile karşılaştırma: alan alan

Durum: **Var**, **Kısmi**, **Yok**, **Engel** (sway, Quickshell veya lisans sınırı). Öncelik: **P0** bir Windows kullanıcısı hemen fark eder, **P1** sık kullanılır, **P2** ayrıntı.

### 4.1 Görev çubuğu

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| Ortalanmış Başlat, Arama, Görev Görünümü, uygulamalar | Var | | |
| Sola hizalama seçeneği | Yok | P1 | Ayarlar → Taskbar behaviors |
| Uygulama gruplama, çalışma/etkin göstergesi | Var | | |
| Sabitlenenleri sürükleyerek sıralama | Yok | P1 | |
| Üzerine gelince canlı önizleme | Engel | P1 | Şu an simge ve başlık var (§3) |
| Atlama listesi (son dosyalar, sabitlenen öğeler) | Kısmi | P1 | Son dosyalar uygulamaya göre listelenebilir |
| Simge üzerinde rozet (okunmamış sayısı) | Yok | P2 | Bildirim sayısı uygulamaya göre |
| Simge üzerinde ilerleme ve dikkat (turuncu yanıp sönme) | Kısmi | P1 | sway `urgent` bilgisi kullanılabilir |
| `Win+1..9` ile sabitlenen uygulamayı açma | Yok | P0 | |
| Görev çubuğu sağ tık → Görev çubuğu ayarları, Görev Yöneticisi | Yok | P1 | |
| Otomatik gizleme | Yok | P2 | |
| Küçük görev çubuğu, birden çok ekranda görev çubuğu seçenekleri | Kısmi | P2 | Her ekranda çubuk var, seçenek yok |
| Tepsi taşma paneli | Var | | Sürükleyerek tepsiye alma yok (P2) |
| Hızlı ayarlar düğmesi (ağ, ses, pil) | Var | | |
| Saat ve tarih iki satır, bildirim zili | Var | | |
| Klavye düzeni göstergesi | Kısmi | P0 | "UN" hatası, Windows biçimi |
| Masaüstünü göster | Var | | `Win+D` eşlemesi yok |
| Sistem göstergeleri (CPU, RAM, sıcaklık) | Ek | | Windows'ta yok, Ayarlar'dan kapatılabilir |

### 4.2 Başlat menüsü

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| Sabitlenenler ızgarası | Var | | Sayfalama ve klasör yok (P1) |
| Sabitlenenleri sürükleyerek sıralama, klasör oluşturma | Yok | P1 | |
| Uygulama sağ tık: Pin to Start, Pin to taskbar, App settings, Uninstall, Open file location | Kısmi | P0 | Şu an sağ tık sabitliyor, menü yok |
| Önerilenler (son dosyalar, yeni yüklenen uygulamalar) | Kısmi | P1 | Yalnızca son dosyalar |
| All: Kategori, Izgara, Liste | Var | | |
| Hesap menüsü, güç menüsü | Var | | Profil resmi yok (P1) |
| Güç düğmesi yanındaki klasör kısayolları (Belgeler, İndirilenler, Ayarlar…) | Yok | P1 | Ayarlar → Start → Folders |
| Başlat'ta yazınca arama | Var | | |

### 4.3 Arama

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| Uygulama, ayar, dosya, web, hesap makinesi | Kısmi | P0 | Hepsi tek listede |
| Sekmeler (All, Apps, Documents, Settings, Folders, Web) | Yok | P0 | |
| En iyi eşleşme paneli (önizleme ve eylemler: Aç, Yönetici olarak çalıştır, Dosya konumu) | Yok | P0 | |
| Son aramalar, en çok kullanılanlar | Kısmi | P1 | Sıralama kullanım sıklığına göre |
| Tek tek Ayarlar seçeneklerinde arama | Kısmi | P1 | Şu an sayfa düzeyinde |

### 4.4 Hızlı ayarlar, bildirimler ve takvim

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| Hızlı ayar kutuları ve alt sayfalar | Var | | |
| Kutuları düzenleme (kalem: ekle, kaldır, sırala) | Yok | P1 | |
| Uçak modu, VPN, mobil erişim noktası, yayınlama, erişilebilirlik kutuları | Yok | P1 | NetworkManager üzerinden |
| Ses çıkışı seçimi, uygulama başına ses | Var | | Ses sayfasında |
| Bildirimleri uygulamaya göre gruplama | Yok | P0 | |
| Uygulama başına bildirim ayarları | Yok | P1 | |
| Odaklanma oturumu (zamanlayıcı) | Yok | P2 | Takvimin altında |
| Takvimde etkinlikler | Yok | P2 | Takvim kaynağı yok |
| Bildirim balonu: satır içi yanıt, eylemler | Var | | |

### 4.5 Pencere yönetimi

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| Snap düzenleri (`Win+Z`) | Var | | |
| `Win+Ok` ile yarıya ya da çeyreğe yaslama, büyütme | Yok | P0 | Şu an odak taşıyor; Windows profilinde değişmeli |
| Kenara sürükleyince yaslama ve üstte snap çubuğu | Yok | P1 | sway'de sürükleme olayı sınırlı |
| Snap Assist (boş yarıya pencere önerisi) | Yok | P1 | Snap sonrası pencere seçici |
| Snap grupları | Yok | P2 | |
| Görev Görünümü, masaüstleri | Var | | Masaüstü adlandırma ve sıralama yok (P1) |
| `Win+Ctrl+D`, `Win+Ctrl+Sol/Sağ`, `Win+Ctrl+F4` | Yok | P0 | |
| Alt+Tab | Var | | Önizleme yok (§3) |
| Küçült ve geri getir | Engel | P0 | Scratchpad ile çözülecek |
| Başlık çubuğu düğmeleri, `Alt+Space` pencere menüsü | Engel / Yok | P1 | §3 |
| Pencere açılma ve kapanma animasyonları | Kısmi | P2 | swayfx ile |

### 4.6 Sistem pencereleri

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| Kilit ekranı | Var | | Hava durumu widget'ı, bildirim sayısı, PIN ve parmak izi yok (P1) |
| Giriş ekranı (SDDM) Windows görünümünde | Yok | P0 | `sddm/` QML temasına Windows varyantı |
| Kullanıcı Hesabı Denetimi | Var | | |
| Kapat iletişim kutusu | Var | | `Alt+F4` masaüstünde bunu açmalı (P1) |
| `Win+X` hızlı bağlantı menüsü | Yok | P0 | |
| `Win+R` Çalıştır kutusu | Yok | P1 | Başlatıcıdaki `>` var |
| Görev Yöneticisi (`Ctrl+Shift+Esc`) | Yok | P0 | btop açılıyor; Rust ile süreç listesi ve QML pencere |
| `Win+P` ekran yansıtma seçimi | Yok | P1 | Rust ile sway çıkış ayarları |
| Ekran alıntısı aracı | Var | | Serbest çizim, metin tanıma ve düzenleyici yok (P2) |
| Emoji paneli | Var | | Kaomoji, semboller, imlece doğrudan yazma yok (P1) |
| Pano geçmişi | Var | | Sabitleme ve doğrudan yapıştırma yok (P1) |
| Ses ve parlaklık göstergesi | Var | | |
| Masaüstü simgeleri ve masaüstü sağ tık menüsü | Yok | P1 | Arka plan katmanında `~/Desktop` |

### 4.7 Ayarlar uygulaması

Windows'un sol menüsü: Home, System, Bluetooth & devices, Network & internet, Personalization, Apps, Accounts, Time & language, Gaming, Accessibility, Privacy & security, Windows Update.

| Windows sayfası | igris karşılığı | Durum | Eksik |
| --- | --- | --- | --- |
| Home | Home | Var | Hesap kartı, bulut kartları gereksiz |
| System → Display | Display | Kısmi | Çözünürlük, ölçek, yenileme hızı, ekran yerleşimi, HDR (P0, Rust ile sway çıkışları) |
| System → Sound | Sound | Var | Aygıt seçimi sayfa içinde (P1) |
| System → Notifications | Notifications | Kısmi | Uygulama başına ayar |
| System → Power & battery | Power & lock | Var | |
| System → Storage | Storage | Kısmi | Disk kullanımı grafiği, temizlik önerileri (P1) |
| System → Multitasking | Yok | Yok | Snap ve Alt+Tab seçenekleri (P1) |
| System → Clipboard | Yok | Yok | Geçmişi aç/kapat, temizle (P1) |
| System → About | About | Var | Cihaz özellikleri ayrıntısı (P2) |
| Bluetooth & devices | Var | Kısmi | Fare, dokunmatik yüzey, klavye, yazıcı sayfaları (P1) |
| Network & internet | Var | Kısmi | VPN, proxy, veri kullanımı, gelişmiş ayarlar (P1) |
| Personalization | Themes + Personalization | Kısmi | Arka plan, vurgu rengi seçici, kilit ekranı, Start, Taskbar, yazı tipleri sayfaları (P0: Taskbar ve Start) |
| Apps | Apps | Kısmi | Yüklü uygulamalar ve kaldırma, varsayılan uygulamalar, başlangıç uygulamaları (P0) |
| Accounts | Yok | Yok | Profil resmi, şifre değiştirme (P1) |
| Time & language | Time & clock | Kısmi | Saat dilimi, bölge, klavye düzenleri ekleme (P0) |
| Gaming | Yok | Yok | Gerek yok, ya da oyun modu (P2) |
| Accessibility | Yok | Yok | Metin boyutu, kontrast, animasyonlar, imleç boyutu (P1) |
| Privacy & security | Yok | Yok | Kamera ve mikrofon kullanan uygulamalar (P1) |
| Windows Update | Yok | Yok | "System update": pacman/AUR güncellemeleri, Rust ile (P0) |

Bunlara ek olarak her sayfada Windows'taki gibi üstte yol (breadcrumb) ve alt sayfa gezintisi gerekli (P0).

### 4.8 Uygulamaların görünüşü

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| GTK uygulamaları Fluent görünümde | Yok | P0 | Kendi `gtk.css` şablonumuz (adw-gtk3 GNOME görünümünde) |
| Qt uygulamaları Fluent görünümde | Yok | P0 | Kendi qt6ct QSS şablonumuz |
| Sağ tık menüleri (GTK, Qt, tepsi) Fluent görünümde | Yok | P0 | Aynı şablonlar |
| Dosya gezgini Windows Gezgini'ne benzesin | Yok | P1 | pcmanfm-qt için QSS, ya da kendi gezginimiz (büyük iş) |
| Terminal (foot) Windows Terminal hissi | Kısmi | P2 | Renkler şemadan, sekme yok |
| İmleç seti | Yok | P2 | Kendi imleçlerimiz |
| Sistem sesleri | Yok | P2 | Kendi seslerimiz, isteğe bağlı |

### 4.9 Kişiselleştirme

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| Duvar kâğıdından otomatik renk | Var | | |
| Vurgu rengi elle seçme (Windows renk paleti ızgarası) | Kısmi | P0 | `igris color` var, Ayarlar'da ızgara yok |
| Vurgu rengini başlık çubuklarında ve Başlat'ta gösterme | Yok | P2 | |
| Slayt gösterisi duvar kâğıdı | Var | | |
| Kilit ekranı arka planı ayrı seçimi | Yok | P2 | |
| Saydamlık | Var | | |

## 5. Kısayollar: Windows profili

Bugünkü sway kısayolları Linux alışkanlıklarıyla Windows'unkiler arasında karışık. Öneri: `templates/sway` içinde tasarıma göre kısayol profili. `igris style windows` aşağıdaki "Windows" sütununu yükler, diğer tasarımlar kendi alışkanlıklarını korur.

| Windows | İşlev | igris bugün | Yapılacak |
| --- | --- | --- | --- |
| Win | Başlat | Super+D / Super+Space | Win'e tek basış (bırakınca açılır) |
| Win+A | Hızlı ayarlar | Super+A | Aynı |
| Win+N | Bildirimler ve takvim | Super+N = rahatsız etmeyin | Değiştir |
| Win+W | Widget'lar | Super+W = duvar kâğıdı | Değiştir |
| Win+E | Dosya gezgini | Super+E = bölme düzeni | Değiştir |
| Win+I | Ayarlar | Super+, | Ekle |
| Win+L | Kilitle | Super+Ctrl+L | Ekle |
| Win+D | Masaüstünü göster | Super+D = başlatıcı | Değiştir |
| Win+V | Pano geçmişi | Super+Shift+V | Değiştir |
| Win+Shift+S | Ekran alıntısı | Super+Shift+S | Aynı |
| Win+. | Emoji | Super+. | Aynı |
| Win+Tab | Görev Görünümü | Super+Tab | Aynı |
| Alt+Tab | Pencere değiştir | Alt+Tab | Aynı |
| Win+Z | Snap düzenleri | Super+Z | Aynı |
| Win+Ok tuşları | Yaslama, büyütme, küçültme | Odak taşıma | Değiştir |
| Win+Ctrl+D / Ok / F4 | Masaüstü ekle, geç, kapat | Yok | Ekle |
| Win+1..9 | Sabitlenen uygulama | Çalışma alanı | Değiştir (çalışma alanı Win+Ctrl+Ok ile) |
| Win+X | Hızlı bağlantı menüsü | Yok | Ekle |
| Win+R | Çalıştır | Super+R = boyutlandırma modu | Değiştir |
| Win+P | Yansıtma | Super+P = üst kapsayıcı | Değiştir |
| Ctrl+Shift+Esc | Görev Yöneticisi | Yok | Ekle |
| Alt+F4 | Pencereyi kapat / Kapat iletişim kutusu | Kısmi | Masaüstünde iletişim kutusu |
| Win+M / Win+Home | Hepsini küçült / diğerlerini küçült | Yok | Küçült kararından sonra |

## 6. Yol haritası

Her aşama küçük commit'lerle ilerler. Her adımdan sonra gizli ekranda açık ve koyu modda görüntü alınır, `node tests/shell.test.js` ve `cargo test` çalıştırılır.

### Aşama 1: Windows'u Windows yapan temeller (P0)

1. Windows kısayol profili (§5) ve Win tuşuna tek basışla Başlat.
2. Küçültme: scratchpad ile; görev çubuğu tıklaması küçültüp geri getirsin; `Win+M`.
3. `Win+Ok` ile yaslama ve `Win+Ctrl` ile masaüstü kısayolları.
4. Klavye düzeni göstergesini düzeltme ("TR / ENG" iki satır).
5. Uygulama sağ tık menüsü (Başlat ve arama): Pin to Start, Pin to taskbar, App settings, Uninstall, Open file location.
6. Arama paneli: sekmeler, en iyi eşleşme ve eylemler.
7. `Win+X` menüsü ve Görev Yöneticisi (Rust süreç listesi, QML pencere: Processes, Performance, Startup apps).
8. GTK ve Qt için kendi Fluent stil şablonlarımız, sağ tık menüleri dahil.
9. Ayarlar: breadcrumb ve alt sayfalar; Display (çözünürlük, ölçek, yerleşim), Apps (yüklü uygulamalar, varsayılan uygulamalar, başlangıç), Time & language (saat dilimi, klavye düzenleri), System update.
10. Giriş ekranının (SDDM) Windows varyantı.
11. Bildirimleri uygulamaya göre gruplama.

### Aşama 2: Günlük kullanım (P1)

- Sabitlenenleri sürükleyerek sıralama ve Başlat klasörleri.
- Atlama listelerinde son dosyalar.
- Güç düğmesi yanındaki klasörler.
- Görev çubuğu ayarları: hizalama, otomatik gizleme, öğeler.
- Hızlı ayarları düzenleme; uçak modu, VPN ve mobil erişim noktası kutuları.
- Snap Assist ve masaüstlerini adlandırma.
- Masaüstü simgeleri ve masaüstü sağ tık menüsü.
- `Win+R`, `Win+P`.
- Emoji paneli: kaomoji, semboller, imlece yazma. Pano: sabitleme.
- Ayarlar: Accounts (profil resmi), Accessibility, Privacy (kamera ve mikrofon), Multitasking, Clipboard; Bluetooth & devices alt sayfaları; Network gelişmiş.
- Kilit ekranı: hava durumu, bildirim sayısı, parmak izi.
- Dosya gezgini görünümü.
- Pencere küçük resimleri (Quickshell veya Rust yakalama).

### Aşama 3: Cila (P2)

Rozetler, ilerleme göstergeleri, odaklanma oturumu, takvim etkinlikleri, imleçler, sesler, animasyonlar, vurgu rengini başlıklarda gösterme, Gaming sayfası.

### Aşama 4: Diğer tasarımlar

Windows tamamlanınca aynı titizlikle macOS, GNOME ve KDE için birer belge ve yol haritası.

## 7. Karar bekleyen konular

1. **İkonlar:** Material Symbols ile mi devam, kendi Fluent ikon çizimlerimiz mi, açık lisanslı bir Fluent ikon fontu mu? Sonuncusu "hazır tema" sayılabilir.
2. **Başlık çubukları:** sway başlıklarını gizleyip uygulama başlıklarına (CSD) mı güvenilsin, kendi düğmeli başlık katmanımız mı yazılsın?
3. **Kısayol profili:** Windows profili `Super+D` ve `Super+W` gibi bugünkü kısayolları değiştirir. Onay gerekli.
4. **Sistem göstergeleri:** CPU, RAM ve sıcaklık Windows'ta görev çubuğunda yok. Varsayılan açık mı kalsın, kapalı mı?
5. **Dosya gezgini:** pcmanfm-qt'yi biçimlendirmek mi, kendi gezginimizi (QML ve Rust) yazmak mı?
