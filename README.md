# 📿 Zikirmatik Plus

Minimalist 2D tasarıma, çoklu stil ve ses desteğine sahip modern bir dijital zikirmatik (tasbeeh) mobil uygulaması.

---

## ✨ Özellikler

- **🎨 4 Farklı 2D Tasarım Stili:**
  - **Stil 1 (Sade Yuvarlak):** Dairesel minimalist sayaç ve şık ilerleme halkası.
  - **Stil 2 (Modern Parmak):** Oval damla gövde, monokrom modern LCD panel ve minik reset butonu.
  - **Stil 3 (Klasik Tally Sayaç):** Üst tarafı geniş ekranlı, alt tarafı daralan konik gövde ve parlak gümüş/metalik butonlar.
  - **Stil 4 (Sevimli Kalp):** 2D kalp formunda özel gövde, kavisli ekran ve kalp sayma butonu.

- **✏️ Akıllı Düzenleme Modu:**
  - Zikirmatik başlığının sağındaki kalem butonuna basıldığında başlık doğrudan yerinde düzenlenir, üstte stil değiştirme okları (`< Stil X >`) ve altta renk paleti açılır. Onay tiki ile kaydedilir.

- **🎯 Sınırsız / Hedefli Mod:**
  - Yeni zikirmatik eklerken hedefli veya sınırsız mod seçilebilir. Sınırsız modda hedef kutusu gizlenir.

- **🏆 Hedefe Ulaşınca Zafer Rozeti & Melodisi:**
  - Belirlenen hedefe ulaşıldığında doğrudan zikirmatiğin üstünde süzülen `✨ Hedefe Ulaşıldı!` rozeti belirir ve zafer melodisi çalar.

- **🔊 Gelişmiş Ses Efektleri & Ses Kontrolü:**
  - Mekanik tık sesi, ferahlatıcı reset sesi, UI buton sesleri ve zafer melodisi.
  - Ayarlar menüsünden 3 kademeli ses seviyesi: **Çok Kısık (%20)**, **Kısık (%50)**, **Normal (%100)** veya tamamen sessiz mod.

- **📱 Alt Zikirmatik Barı:**
  - Kaydedilen zikirlerin 1:1 orantılı minyatür 2D cihaz modellerinin yer aldığı yatay kaydırmalı şeffaf bar.

- **🌍 Çoklu Dil & 🌓 Tema:**
  - Türkçe 🇹🇷, İngilizce 🇬🇧, Arapça 🇸🇦 dil desteği.
  - Karanlık Mod ve Aydınlık Mod geçişi.
  - Tüm tercihler yerel hafızada (`SharedPreferences`) kalıcı olarak saklanır.

---

## 🛠️ Teknolojiler

- **Flutter / Dart**
- **Provider** (State Management)
- **Shared Preferences** (Local Storage)
- **Audioplayers** (Real-time synthesized PCM sound engine)
