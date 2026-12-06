# YBST – Üniversite Bilgi Sistemi

UBS/OBS tarzı, tek dosyalık bir öğrenci bilgi sistemi örneği. Arayüz düz HTML/CSS/JS, veritabanı Supabase (PostgreSQL).
Tüm veriler anonimdir (50 öğrenci, 3 bölüm, 10 öğretim elemanı).

## Özellikler

**Öğrenci paneli:** not listesi, transkript, final simülatörü, devamsızlık, ders programı, sınav takvimi, ders kaydı,
yemekhane menüsü, kütüphane (doluluk ve rezervasyon), yemek kartı, ring servisleri, etkinlikler, öğrenci toplulukları,
kariyer ve staj, belge talepleri, mesajlar, kampüs haritası.

**Yönetici (öğretim elemanı) paneli:** atanan derslerin öğrenci listesi, vize/final/devamsızlık girişi,
canlı ortalama ve harf notu, CSV dışa aktarma. Girilen final notu öğrencinin hesabına yansır ve öğrenciye mesaj gider.

## Kurulum

1. [Supabase](https://supabase.com)'de yeni bir proje oluşturun.
2. SQL Editor'de sırayla çalıştırın: `schema.sql`, `schema_extra.sql`, `schema_admin.sql`
   (`schema_admin.sql` içindeki yönetici kullanıcı adı ve şifresini kendinize göre değiştirin).
3. `index.html` içindeki `SUPABASE_URL` ve `SUPABASE_KEY` değerlerini kendi projenizin URL'si ve publishable anahtarıyla değiştirin.
4. Siteyi yerelde açmak için: `node serve.js` → http://localhost:5174

## Güvenlik notları

- Tablolarda RLS açıktır ve anon role doğrudan erişim yoktur; veri yalnızca `security definer` RPC fonksiyonlarıyla okunur/yazılır.
- Yönetici şifresi veritabanında bcrypt ile saklanır. Demo amaçlı basit PIN/şifre mantığı kullanılır; canlı kullanım için Supabase Auth'a geçilmelidir.
- "Ben robot değilim" kutusu basit bir arayüz kontrolüdür, gerçek bot koruması değildir.
- Kütüphane doluluğu simüle edilmiş demo verisidir.
