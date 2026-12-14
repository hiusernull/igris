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
23. **Ayarlar, Windows menü düzeninde:** System grubu (Display, Sound, Notifications, Power, Storage, Multitasking, Clipboard, About), Bluetooth & devices (Mouse, Touchpad), Network & internet (VPN, uçak modu, gelişmiş ayarlar), Personalization (Themes, Lock screen, Taskbar, Start, Fonts), Apps, Accounts (profil resmi, parola), Time & language, Accessibility, Privacy & security, System update.
24. **Masaüstü:** simgeler ve sağ tık menüsü, Snap Assist, masaüstünde `Alt+F4` ile Kapat iletişim kutusu, `Win+P` yansıtma, `Win+R` Çalıştır kutusu.
25. **Görev çubuğu ve Başlat:** sabitlenenleri sürükleyerek sıralama, atlama listesinde son dosyalar ve görevler, dikkat isteyen pencerede turuncu yanıp sönme, güç düğmesi yanında klasörler.
26. **Paneller:** hızlı ayarlarda düzenleme ve sıralama, uçak modu; pano sabitleme ve geçmişi kapatma; emoji panelinde kaomoji ve semboller; kilit ekranında hava durumu ve bildirim sayısı.
27. **Görev Yöneticisi:** App history, Startup apps, Users, Details ve Services sayfaları.
28. **Arama:** tek tek ayar seçeneklerinde arama, arama ana sayfası (son aramalar, en çok kullanılanlar, hızlı aramalar).
29. **Başlat:** klasörler, App settings, son eklenen uygulamalar, vurgu rengi seçeneği.
30. **Görev çubuğu:** otomatik gizleme, küçük düğmeler, birden çok ekran seçenekleri, bildirim rozetleri, Unity ilerleme çubuğu ve sayacı, Fluent tepsi menüleri.
31. **Pencere ve masaüstleri:** `Alt+Space` pencere menüsü, `Win+Home`, `Win+Ctrl+Ok`, Görev Görünümü'nde adlandırma ve sürükleyerek sıralama.
32. **Ayarlar:** Sound aygıt seçimi, Printers & scanners, Proxy, Mobile hotspot, veri kullanımı, About özellikleri, bölge biçimleri, karşıtlık temaları, Gaming, kilit ekranı için ayrı resim, başlık çubuklarında vurgu rengi.
33. **Paneller:** VPN ve Erişilebilirlik kutuları, odaklanma oturumu, bildirim sesi, pano ve emoji seçiminin imlece yapıştırılması.
34. **Uygulamalar:** pcmanfm-qt için Gezgin benzeri QSS.

## 3. Bilinen sınırlar ve sorunlar

| Konu | Durum | Neden / çözüm yolu |
| --- | --- | --- |
| Canlı oturum eski sway'de | **Yeniden giriş gerekli** | swayfx kurulduktan önce başlamış bir oturum. Bulanıklık, köşe, gölge, yeni kısayollar, fare ayarları ve pano geçmişi anahtarı yeniden girişten sonra gelir. |
| Pencere küçük resimleri (önizleme) | Var | `igris thumbs` (`ext-image-copy-capture`) pencereleri JPEG olarak yakalar; Görev Görünümü, Alt+Tab ve görev çubuğu önizlemesi açılırken tazelenir. Görüntü canlı akış değil, açılış anındaki karedir. |
| Küçült (minimize) | Var | Küçült = scratchpad. Görev çubuğu ve `igris raise` geri getiriyor. |
| Pencere başlık çubuğu düğmeleri | Yok | sway başlık çubuğuna düğme koymuyor. Seçenekler: başlıkları gizleyip uygulamaların kendi başlığına (CSD) izin vermek, ya da pencere üstünde açılan kendi başlık katmanımız. |
| Klavye düzeni göstergesi | Düzeltildi | Windows gibi iki satır; tek düzende gizli. |
| Renkler | Var | Windows stilinde yüzeyler nötr gri (koyu: #202020, #2b2b2b; açık: #f3f3f3), vurgu rengi tohumdan gelir. Diğer stiller duvar kâğıdı tonlu paleti korur. |
| Yazı tipi | Kısmi | Segoe UI Variable lisanslı, Selawik depolarda yok. Inter kullanılıyor. |
| İkonlar | Var | Fluent System Icons (MIT) Windows tasarımında; karşılığı olmayanlar Material'e düşüyor. |
| Bellek | Yüksek | Yazılımla çizimde ~212 MB. Kapalı panellerin bellekten atılması ve resim önbellekleri incelenmeli. |
| Test güvenliği | Düzeltildi | Test betiği artık yalnızca gizli ekranda çalışıyor. Ses ve tema gibi sistem ayarına dokunan testler ayrı ortamda yapılmalı. |

## 4. Windows ile karşılaştırma: alan alan

Durum: **Var**, **Kısmi**, **Yok**, **Engel** (sway, Quickshell veya lisans sınırı). Öncelik: **P0** bir Windows kullanıcısı hemen fark eder, **P1** sık kullanılır, **P2** ayrıntı.

### 4.1 Görev çubuğu

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| Ortalanmış Başlat, Arama, Görev Görünümü, uygulamalar | Var | | |
| Sola hizalama seçeneği | Var | | Personalization › Taskbar |
| Uygulama gruplama, çalışma/etkin göstergesi | Var | | |
| Sabitlenenleri sürükleyerek sıralama | Var | | |
| Üzerine gelince önizleme | Var | | Pencerenin küçük resmi, başlık ve kapatma düğmesi; kare, üzerine gelindiğinde alınır |
| Atlama listesi (son dosyalar, görevler) | Var | | `igris jump`: recently-used.xbel ve MIME türüne göre dosyalar, masaüstü eylemleri |
| Simge üzerinde rozet (okunmamış sayısı) | Var | | Uygulamanın bildirim sayısı; Taskbar ayarından kapatılabilir |
| Simge üzerinde ilerleme ve dikkat (turuncu yanıp sönme) | Var | | Dikkat sway `urgent`; ilerleme ve sayı Unity LauncherEntry (`igris progress`) |
| `Win+1..9` ile sabitlenen uygulamayı açma | Var | | |
| Görev çubuğu sağ tık → Görev çubuğu ayarları, Görev Yöneticisi | Var | | Arama, Görev Görünümü, widget ve köşe seçenekleri |
| Otomatik gizleme | Var | | Alt kenara gelince ya da bir panel açılınca görünür |
| Küçük görev çubuğu, birden çok ekranda görev çubuğu seçenekleri | Var | | Küçük düğmeler, tüm ekranlarda göster, uygulamaların hangi çubukta görüneceği |
| Tepsi taşma paneli | Var | | Sürükleyerek tepsiye alma yok (P2) |
| Hızlı ayarlar düğmesi (ağ, ses, pil) | Var | | |
| Saat ve tarih iki satır, bildirim zili | Var | | |
| Klavye düzeni göstergesi | Var | | |
| Masaüstünü göster | Var | | |
| Sistem göstergeleri (CPU, RAM, sıcaklık) | Ek | | Windows'ta yok, Ayarlar'dan kapatılabilir |

### 4.2 Başlat menüsü

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| Sabitlenenler ızgarası | Var | | Sayfalama yok (P2) |
| Sabitlenenleri sürükleyerek sıralama, klasör oluşturma | Var | | Bir simgeyi ötekinin ortasına bırakınca klasör olur; ad değiştirilebilir |
| Uygulama sağ tık: Pin to Start, Pin to taskbar, App settings, Uninstall, Open file location | Var | | |
| Önerilenler (son dosyalar, yeni yüklenen uygulamalar) | Var | | Son açılanlar, son dosyalar ve son 7 günde eklenen uygulamalar |
| All: Kategori, Izgara, Liste | Var | | |
| Hesap menüsü, güç menüsü | Var | | Profil resmi `~/.face` |
| Güç düğmesi yanındaki klasör kısayolları (Belgeler, İndirilenler, Ayarlar…) | Var | | Personalization › Start › Folders |
| Başlat'ta yazınca arama | Var | | |

### 4.3 Arama

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| Uygulama, ayar, dosya, web, hesap makinesi | Var | | |
| Sekmeler (All, Apps, Documents, Settings, Folders, Web) | Var | | |
| En iyi eşleşme paneli (önizleme ve eylemler: Aç, Yönetici olarak çalıştır, Dosya konumu) | Var | | Yönetici olarak çalıştır yok |
| Son aramalar, en çok kullanılanlar | Var | | Arama düğmesi ve `Win+S` arama ana sayfasını açar |
| Tek tek Ayarlar seçeneklerinde arama | Var | | 45 seçenek doğrudan alt sayfaya gider |

### 4.4 Hızlı ayarlar, bildirimler ve takvim

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| Hızlı ayar kutuları ve alt sayfalar | Var | | |
| Kutuları düzenleme (kalem: ekle, kaldır, sırala) | Var | | Düzenleme modunda sürükleyerek sıralama |
| Uçak modu, VPN, mobil erişim noktası, yayınlama, erişilebilirlik kutuları | Kısmi | P3 | Uçak modu, VPN, Erişilebilirlik kutuları; erişim noktası Ağ ayarlarında; yayınlama yok |
| Ses çıkışı seçimi, uygulama başına ses | Var | | Ses sayfasında |
| Bildirimleri uygulamaya göre gruplama | Var | | |
| Uygulama başına bildirim ayarları | Var | | Notifications sayfasında uygulama listesi |
| Odaklanma oturumu (zamanlayıcı) | Var | | Takvimin altında; süre boyunca Rahatsız Etmeyin açık, saatte geri sayım |
| Takvimde etkinlikler | Yok | P2 | Takvim kaynağı yok |
| Bildirim balonu: satır içi yanıt, eylemler | Var | | |

### 4.5 Pencere yönetimi

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| Snap düzenleri (`Win+Z`) | Var | | |
| `Win+Ok` ile yarıya ya da çeyreğe yaslama, büyütme | Var | | `igris snap` |
| Kenara sürükleyince yaslama ve üstte snap çubuğu | Yok | P1 | sway'de sürükleme olayı sınırlı |
| Snap Assist (boş yarıya pencere önerisi) | Var | | Multitasking'den kapatılabilir |
| Snap grupları | Var | | Görev çubuğu önizlemesinde aynı masaüstünde yaslanmış pencereler "Group" kartı olarak görünür; tıklayınca grup öne gelir |
| Görev Görünümü, masaüstleri | Var | | Ada tıklayıp yeniden adlandırma, sürükleyerek sıralama |
| `Win+Ctrl+D`, `Win+Ctrl+Sol/Sağ`, `Win+Ctrl+F4` | Var | | |
| Alt+Tab | Var | | Önizleme yok (§3); yalnızca bu masaüstü seçeneği var |
| Küçült ve geri getir | Var | | `Win+M`, `Win+Shift+M`, görev çubuğu |
| Başlık çubuğu düğmeleri, `Alt+Space` pencere menüsü | Kısmi | P2 | `Alt+Space` menüsü var (Restore, Minimize, Maximize, Close); başlık çubuğu düğmeleri uygulamaya bağlı |
| Pencere açılma ve kapanma animasyonları | Kısmi | P2 | swayfx ile |

### 4.6 Sistem pencereleri

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| Kilit ekranı | Var | | Hava durumu, bildirim sayısı, medya; PIN ve parmak izi yok (P1) |
| Giriş ekranı (SDDM) Windows görünümünde | Var | | `sddm/Fluent.qml`; `igris sddm` ile kurulur |
| Kullanıcı Hesabı Denetimi | Var | | |
| Kapat iletişim kutusu | Var | | Masaüstünde `Alt+F4` açar |
| `Win+X` hızlı bağlantı menüsü | Var | | |
| `Win+R` Çalıştır kutusu | Var | | Geçmiş listesi; `igris open` kabuk kullanmadan çalıştırır |
| Görev Yöneticisi (`Ctrl+Shift+Esc`) | Var | | Processes, Performance, App history, Startup apps, Users, Details, Services |
| `Win+P` ekran yansıtma seçimi | Var | | Çoğaltma sway'de yok |
| Ekran alıntısı aracı | Var | | Serbest çizim, metin tanıma ve düzenleyici yok (P2) |
| Emoji paneli | Var | | Emoji, kaomoji, semboller; seçim imlece yazılır (wtype) |
| Pano geçmişi | Var | | Sabitleme ve odaktaki uygulamaya doğrudan yapıştırma |
| Ses ve parlaklık göstergesi | Var | | |
| Masaüstü simgeleri ve masaüstü sağ tık menüsü | Var | | This PC, Recycle Bin, `~/Desktop` |

### 4.7 Ayarlar uygulaması

Windows'un sol menüsü: Home, System, Bluetooth & devices, Network & internet, Personalization, Apps, Accounts, Time & language, Gaming, Accessibility, Privacy & security, Windows Update.

| Windows sayfası | igris karşılığı | Durum | Eksik |
| --- | --- | --- | --- |
| Home | Home | Var | Hesap kartı, bulut kartları gereksiz |
| System → Display | Display | Var | HDR yok (P2) |
| System → Sound | Sound | Var | Çıkış ve giriş aygıtı seçimi sayfada |
| System → Notifications | Notifications | Var | |
| System → Power & battery | Power & lock | Var | |
| System → Storage | Storage | Var | Kategoriler, küçük resim, çöp ve paket önbelleği temizliği |
| System → Multitasking | Multitasking | Var | Snap önerileri, Alt+Tab kapsamı |
| System → Clipboard | Clipboard | Var | Geçmişi aç/kapat, temizle, sabitlenenler |
| System → About | About | Var | Cihaz ve sistem özellikleri, Copy düğmeleri (`igris about`) |
| Bluetooth & devices | Var | Var | Mouse, Touchpad, Printers & scanners (CUPS) |
| Network & internet | Var | Var | VPN, Proxy, Mobile hotspot, uçak modu, gelişmiş ayarlar, açılıştan beri veri kullanımı |
| Personalization | Themes + Personalization | Var | Themes, Lock screen, Taskbar, Start, Fonts |
| Apps | Apps | Var | Yüklü uygulamalar, varsayılan uygulamalar, başlangıç |
| Accounts | Accounts | Var | Profil resmi, parola değiştirme |
| Time & language | Time & language | Var | Kısa tarih biçimi ve haftanın ilk günü |
| Gaming | Gaming | Var | Oyun modu (Rahatsız Etmeyin ve performans güç modu), yakalamalar, Win+Alt+R kayıt |
| Accessibility | Accessibility | Var | Karşıtlık temaları (Aquatic, Desert, Dusk, Night sky) kabukta |
| Privacy & security | Privacy & security | Var | Kamera ve mikrofon kullanan uygulamalar |
| Windows Update | System update | Var | AUR yok |

Sol menü Windows sırasındadır; Display, Sound, Notifications, Power, Storage, Multitasking, Clipboard ve About, System altında toplanır. Her sayfada üstte yol (breadcrumb) vardır.

### 4.8 Uygulamaların görünüşü

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| GTK uygulamaları Fluent görünümde | Var | | `templates/windows/gtk.css` |
| Qt uygulamaları Fluent görünümde | Var | | `templates/windows/qt.qss` |
| Sağ tık menüleri (GTK, Qt, tepsi) Fluent görünümde | Var | | GTK ve Qt şablonlarda; tepsi menüleri kabuğun kendi menüsüyle (alt menüler dahil) |
| Dosya gezgini Windows Gezgini'ne benzesin | Kısmi | P2 | pcmanfm-qt için Fluent QSS: araç çubuğu, yol çubuğu, yan bölme, sekmeler, başlıklar, durum çubuğu; komut çubuğu ve ayrıntı bölmesi yok |
| Terminal (foot) Windows Terminal hissi | Kısmi | P2 | Renkler şemadan, sekme yok |
| İmleç seti | Var | | `igris cursors` açık renkli, koyu çerçeveli Igris imleç temasını üretir (ok, el, metin, boyutlandırma, taşıma, bekleme, yasak); Windows stilinde tema uygulanırken seçilir |
| Sistem sesleri | Kısmi | P3 | Bildirim sesi (freedesktop ses teması, `pw-play`), Bildirimler ayarından kapatılabilir; kendi ses setimiz yok |

### 4.9 Kişiselleştirme

| Özellik | Durum | Öncelik | Not |
| --- | --- | --- | --- |
| Duvar kâğıdından otomatik renk | Var | | |
| Vurgu rengi elle seçme (Windows renk paleti ızgarası) | Var | | Personalization › Colors: 48 renk, son renkler, özel renk |
| Vurgu rengini başlık çubuklarında ve Başlat'ta gösterme | Var | | Colors sayfasında iki anahtar; başlıklar sway `client.focused` ile |
| Slayt gösterisi duvar kâğıdı | Var | | |
| Kilit ekranı arka planı ayrı seçimi | Var | | Masaüstüyle aynı ya da Wallpapers/Pictures klasöründen ayrı resim |
| Saydamlık | Var | | |

## 5. Kısayollar: Windows profili

Bugünkü sway kısayolları Linux alışkanlıklarıyla Windows'unkiler arasında karışık. Öneri: `templates/sway` içinde tasarıma göre kısayol profili. `igris style windows` aşağıdaki "Windows" sütununu yükler, diğer tasarımlar kendi alışkanlıklarını korur.

| Windows | İşlev | igris bugün | Yapılacak |
| --- | --- | --- | --- |
| Win | Başlat | Super+D / Super+Space | Win'e tek basış (bırakınca açılır) |
| Win+A | Hızlı ayarlar | Super+A | Aynı |
| Win+N | Bildirimler ve takvim | Super+N = rahatsız etmeyin | Değiştir |
| Win+W | Widget'lar | Super+W | Var |
| Win+E | Dosya gezgini | Super+E | Var |
| Win+I | Ayarlar | Super+I | Var |
| Win+L | Kilitle | Super+L | Var |
| Win+D | Masaüstünü göster | Super+D | Var |
| Win+V | Pano geçmişi | Super+V | Var |
| Win+Shift+S | Ekran alıntısı | Super+Shift+S | Var |
| Win+. | Emoji | Super+. | Aynı |
| Win+Tab | Görev Görünümü | Super+Tab | Aynı |
| Alt+Tab | Pencere değiştir | Alt+Tab | Aynı |
| Win+Z | Snap düzenleri | Super+Z | Aynı |
| Win+Ok tuşları | Yaslama, büyütme, küçültme | `igris snap` | Var |
| Win+Ctrl+D / Ok / F4 | Masaüstü ekle, geç, kapat | Super+Ctrl+D/Sol/Sağ/F4 | Var |
| Win+1..9 | Sabitlenen uygulama | Görev çubuğu sırası | Var |
| Win+X | Hızlı bağlantı menüsü | Super+X | Var |
| Win+R | Çalıştır | Super+R | Var |
| Win+P | Yansıtma | Super+P | Var |
| Ctrl+Shift+Esc | Görev Yöneticisi | Ctrl+Shift+Esc | Var |
| Alt+F4 | Pencereyi kapat / Kapat iletişim kutusu | Alt+F4 | Var |
| Win+M / Win+Home | Hepsini küçült / diğerlerini küçült | Super+M / Super+Home | Var |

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

Bitti. Engelli kalan: kenara sürükleyerek yaslama (sway sürükleme olayı vermiyor).

### Aşama 3: Cila (P2)

Bitenler: rozetler, ilerleme göstergeleri, odaklanma oturumu, bildirim sesi, vurgu rengini başlıklarda gösterme, Gaming sayfası, karşıtlık temaları. Kalanlar: takvim etkinlikleri (kaynak yok), kendi imleç ve ses setimiz, Snap grupları, terminalde sekmeler, Gezgin komut çubuğu, parmak izi (bu cihazda okuyucu yok).

### Aşama 4: Diğer tasarımlar

Windows tamamlanınca aynı titizlikle macOS, GNOME ve KDE için birer belge ve yol haritası.

## 7. Karar bekleyen konular

1. **İkonlar:** Material Symbols ile mi devam, kendi Fluent ikon çizimlerimiz mi, açık lisanslı bir Fluent ikon fontu mu? Sonuncusu "hazır tema" sayılabilir.
2. **Başlık çubukları:** sway başlıklarını gizleyip uygulama başlıklarına (CSD) mı güvenilsin, kendi düğmeli başlık katmanımız mı yazılsın?
3. **Kısayol profili:** Windows profili `Super+D` ve `Super+W` gibi bugünkü kısayolları değiştirir. Onay gerekli.
4. **Sistem göstergeleri:** CPU, RAM ve sıcaklık Windows'ta görev çubuğunda yok. Varsayılan açık mı kalsın, kapalı mı?
5. **Dosya gezgini:** pcmanfm-qt'yi biçimlendirmek mi, kendi gezginimizi (QML ve Rust) yazmak mı?
