# Super Mario: Radiant Kingdom

Parlaq, sürətli, 60/120 FPS çarpaz-platformalı (**Windows**, **Android** və **iOS**) Super Mario üslublu platforma oyunu.

## Xüsusiyyətlər
- **3 Fərqli Parlaq Dünya + Boss Döyüşü:**
  - **1-1: Günəşli Göbələk Vadisi** (*Sunlit Mushroom Meadow*) — `?` bloklar, sikkə qövsləri, borular, Piranha bitkiləri, Goomba və Koopa düşmənləri, yaylı tramplin, Checkpoint bayrağı.
  - **1-2: Mərcan Kristal Səmaları** (*Coral Crystal Skyways*) — parlaq mərcan-bənövşəyi səma, hərəkətli platformalar, Starman yenilməzlik gücü, Spiny və Red Koopa.
  - **1-3: Ulduz İşıqlı Lava Qalası** (*Starlight Lava Fortress*) — neon aurora səması, lava körpüləri, Fire Flower stansiyaları və **King Koopa Rex (5 HP)** final boss döyüşü!
- **Oyuna Əlavə Edilmiş Yeniliklər:**
  - **Air Dash (`E` / `K` / `DASH`)**: Havada ani üfüqi sıçrayış və parlayan izlər; yerə toxunduqda və ya düşmənə zərbə vurduqda yenilənir.
  - **Ground Pound (`↓` / `S` havada)**: Yerə güclü şaquli zərbə.
  - **Combo Fever (`x2` – `x5`)**: Ardıcıl düşmən məhvləri üçün artan xal çarpanı.
  - **Dinamik Kamera**: Hamar izləmə, baxış istiqamətinə görə look-ahead, sərhəd kilidləməsi və mikro ekran titrəməsi.
  - **Daxili 8-bit Audio Sintezatoru**: Xarici səs fayllarına ehtiyac olmadan Windows (`winmm`), Android (`SoundPool` + `MediaPlayer`) və iOS (`AVAudioPlayer`) üçün yerli səs effektləri və musiqi.

## İdarəetmə
### Windows Klaviatura
- `←` / `→` və ya `A` / `D`: Sola / Sağa hərəkət
- `Space` / `↑` / `W`: Tullanma (dəyişkən hündürlük)
- `Shift` / `J` / `X`: Sürətli qaçış & Alov Topu (Fire Mario)
- `E` / `K`: Hava Atılması (Air Dash)
- `↓` / `S`: Əyilmək / Havada Ground Pound
- `P` / `Esc`: Fasilə | `M`: Səs | `F11`: Tam ekran

### Android & iOS Multi-Touch
- Sol tərəfdə `◀`, `▼`, `▶` oxları; sağ tərəfdə `DASH`, `FIRE/RUN` və `JUMP` düymələri (ekranın yuxarı sağından istənilən vaxt açıb-bağlamaq olar).

## Platforma Build-ləri
```bash
# Testlər və Statik Analiz
flutter analyze
flutter test

# Windows Release (.exe)
flutter build windows --release

# Android Release (.apk / .aab)
flutter build apk --release
flutter build appbundle --release

# iOS Release (macOS üzərində)
flutter build ios --release --no-codesign
```
GitHub Actions workflow (`.github/workflows/build_all_platforms.yml`) hər push zamanı **Windows**, **Android** və **iOS** buraxılışlarını avtomatik qurur.
