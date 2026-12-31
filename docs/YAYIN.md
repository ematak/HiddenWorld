# Kayıp Eser – Yayın rehberi (Google Play)

Bu belge, oyunu Play Store'a çıkarmak için yapılacakları sırayla anlatır.
Kodla ilgili kısımlar hazır; aşağıdaki adımların çoğu senin hesaplarında
yapılması gereken işlerdir.

## 1. Yükleme anahtarı (bir kere yapılır)

Play'e yüklenen her sürüm aynı anahtarla imzalanmalıdır. Anahtarı **sen**
oluşturursun; parolaları kimseyle paylaşma, bir parola yöneticisinde sakla.
Anahtar dosyasını kaybedersen Play Console'dan "yükleme anahtarı sıfırlama"
istemen gerekir.

1. PowerShell'de (Android Studio'nun Java'sı ile) şu komutu çalıştır.
   Parolaları komut sana soracak:

   ```powershell
   & "C:\Program Files\Android\Android Studio\jbr_\bin\keytool.exe" -genkeypair -v -keystore "$env:USERPROFILE\gizli-dunya-upload.jks" -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. `android/key.properties` adlı bir dosya oluştur (git'e girmez):

   ```properties
   storeFile=C:/Users/<kullanıcı>/gizli-dunya-upload.jks
   storePassword=<anahtar deposu parolası>
   keyAlias=upload
   keyPassword=<anahtar parolası>
   ```

3. Bu dosya varken `flutter build appbundle` kendi anahtarınla imzalar;
   yokken deneme anahtarıyla imzalar (Play bunu kabul etmez).

4. Anahtar dosyasının (`.jks`) ve parolaların yedeğini al.

## 2. Sürüm numarası

`pubspec.yaml` içindeki `version: 1.0.0+1`:
- `1.0.0` oyuncuların gördüğü sürüm,
- `+1` Play'in sürüm kodu: **her yüklemede bir artmalı** (`+2`, `+3` …).

## 3. Paketi derlemek

```powershell
flutter build appbundle --release --split-debug-info=build/symbols
```

`--split-debug-info` hata ayıklama bilgisini oyunun dışında tutar; oyun küçülür,
davranışı değişmez. `build/symbols` klasörünü her sürüm için sakla: bir çökme
kaydı ancak onunla okunur (`flutter symbolize`).

Çıktı: `build/app/outputs/bundle/release/app-release.aab`. Play'e bu dosya
yüklenir; Play her telefona yalnızca ona uyan parçaları gönderir.

Not: Android SDK'nın yolunda boşluk var
(`C:\Users\Mustafa ATAK\...`). Bu yüzden derleme sonunda
"failed to strip debug symbols" uyarısı çıkıyor ve komut hata koduyla
bitiyor; `.aab` yine de üretiliyor ve Play kabul ediyor. Kalıcı çözüm SDK'yı
boşluksuz bir yola taşımak ya da oraya bir bağlantı (junction) açıp
`flutter config --android-sdk` ile göstermektir.

## 4. AdMob (gerçek reklamlar)

> Yapıldı (13 Aralık 2026): AdMob'da "Gizli Dünya" Android uygulaması
> (`ca-app-pub-6425907894199062~6718236299`), "Gizli Dunya - Gecis" ve
> "Gizli Dunya - Odullu" reklam birimleri oluşturuldu ve kimlikler koda
> girildi. Play'de yayınlanınca AdMob'da uygulamaya mağaza bağlanmalı
> (Uygulamalar → Mağaza ekle); o zamana kadar reklam sunumu sınırlı.

1. https://admob.google.com → Uygulama ekle → Android → "Gizli Dünya".
2. İki reklam birimi oluştur: **Ödüllü** ve **Geçiş (Interstitial)**.
3. Kimlikleri yerleştir:
   - Uygulama kimliği (`ca-app-pub-…~…`): `android/gradle.properties`
     içinde `admobAppId=` satırının başındaki `#` işaretini kaldırıp yaz.
   - Reklam birimleri (`ca-app-pub-…/…`):
     `lib/features/monetization/domain/ad_units.dart` içindeki
     `_androidRewarded` ve `_androidInterstitial`.
4. Gerçek kimlikler **yalnızca sürüm (release) derlemelerinde** kullanılır;
   geliştirme derlemeleri hep Google'ın test reklamlarını gösterir. Kendi
   reklamlarına asla tıklama, AdMob hesabı kapanabilir.
5. AdMob → Gizlilik ve mesajlaşma → **GDPR (AB) onay mesajını** oluştur ve
   yayınla. Oyun bu mesajı AB'deki oyunculara açılışta gösterir.
6. `app-ads.txt`: AdMob'un verdiği satırı, Play'de yazdığın web sitesinin
   kök dizinine koy (ör. `https://siten.com/app-ads.txt`).

## 5. Play Console

1. Uygulama oluştur: ad **Kayıp Eser: Tarihi Nesne Avı**, varsayılan dil Türkçe, Oyun,
   Ücretsiz.
2. **Uygulama içi ürünler** (Para kazanma → Ürünler):

   | Ürün kimliği | Tür | Öneri fiyat |
   |---|---|---|
   | `remove_ads` | Tek seferlik (tüketilmeyen) | 49,99 ₺ |
   | `gold_500` | Tüketilebilir | 19,99 ₺ |
   | `gold_1500` | Tüketilebilir | 49,99 ₺ |
   | `gold_4000` | Tüketilebilir | 99,99 ₺ |

   Kimlikler birebir aynı olmalı. Ürünler ancak uygulama bir test kanalına
   yüklendikten sonra çalışır.
3. **Gizlilik politikası** bağlantısı: `docs/gizlilik-politikasi.md`
   metnini bir web sayfasında yayınla (ör. GitHub Pages, Google Sites) ve
   adresini gir.
4. **Reklam içerir**: Evet.
5. **Hedef kitle**: 13 yaş ve üstü önerilir. 13 yaş altını seçersen
   "Aileler" politikası devreye girer; reklam ayarlarının buna göre
   değişmesi gerekir (bana söyle).
6. **İçerik derecelendirme** anketi: şiddet, kumar, kullanıcı etkileşimi
   yok; uygulama içi satın alma var.
7. **Veri güvenliği** formu: aşağıdaki bölüme göre doldur.
8. **Mağaza girişi**: metinler `docs/magaza-metinleri.md`, ekran
   görüntüleri `docs/store/play` klasöründe. İkon: `docs/store/icon_512.png`
   (512×512).
9. Önce **Kapalı test** kanalına yükle, kendini ve birkaç arkadaşını test
   kullanıcısı olarak ekle. Yeni geliştirici hesaplarında üretime
   çıkmadan önce 12 test kullanıcısıyla 14 gün kapalı test şartı var.

## 6. Veri güvenliği formu için yanıtlar

Oyunun kendisi sunucuya veri göndermez; ilerleme yalnızca telefonda tutulur.
Veriyi toplayan, oyuna eklenmiş Google hizmetleridir:

- **Google Mobile Ads (AdMob)**: Cihaz kimlikleri (reklam kimliği),
  uygulama etkileşimleri, yaklaşık konum (IP'den), tanılama verisi. Amaç:
  reklam, analiz, dolandırıcılık önleme. Şifreli aktarılır.
- **Google Play Faturalandırma**: Satın alma geçmişi. Amaç: uygulama
  işlevi.
- Veriler satılmaz. Hesap yok, bu yüzden "veri silme isteği" kısmında
  oyunu kaldırmanın yerel veriyi sildiği yazılabilir.

## 7. 2.0.0: ad değişikliği (Gizli Dünya → Kayıp Eser)

Hepsi 2.0.0 yayına çıkarken, aynı gün yapılır:

1. **Play Console** → Mağaza girişi: ad, kısa ve tam açıklama
   (`docs/magaza-metinleri.md`), simge (`tool/icon/icon_512.png`), özellik
   grafiği ve ekran görüntüleri (`docs/store/`). Yapay zeka etiketlerini
   yeniden işaretle.
2. **App Store Connect** → yeni sürüm 2.0.0 aç; ad, alt başlık, metinler
   (`docs/app-store-metinleri.md`) ve ekran görüntüleri. Ad ancak yeni bir
   sürümle değişir.
3. **Gizlilik politikası**: Google Sites sayfasının başlığını ve metnini
   `docs/gizlilik-politikasi.md` ile değiştir. Adresi aynı kalabilir.
4. **AdMob** → iki uygulamanın görünen adını Kayıp Eser yap (reklam
   kimlikleri değişmez).
5. Paket adı (`com.afasoft.hiddenworld`), imza anahtarı ve satın alma ürünleri
   **değişmez**; değişirse oyuncular güncellemeyi alamaz.
6. Yayın paketi `OPEN_ALL` ve `TEST_ADS` olmadan derlenir.

## 8. Yayın öncesi kontrol listesi

- [ ] `android/key.properties` ve `.jks` hazır, yedeklendi
- [ ] Gerçek AdMob kimlikleri yerinde, AdMob'da GDPR mesajı yayında
- [ ] Play'de satıcı hesabı ve 4 ürün (31 Aralık 2026: bekliyor; ürün yokken
      Android'de satın alma bölümü görünmez, açılınca kendiliğinden gelir)
- [ ] Gizlilik politikası yayında, bağlantısı girildi
- [ ] `version` sürüm kodu artırıldı
- [ ] `flutter test` geçiyor, telefonda son bir tur oynandı
- [ ] `.aab` kapalı test kanalına yüklendi
