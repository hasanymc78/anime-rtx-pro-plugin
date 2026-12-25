# anime-rtx-pro
> [!IMPORTANT]
> **Otomatik GPU Seçimi Hakkında Önemli Bildiri / Important Notice on Automatic GPU Selection:**
> `install.sh` tarafından kurulan otomatik en güçlü GPU seçici (`~/.local/bin/mpv`), bazı Linux dağıtımlarında, Wayland/X11 oturumlarında veya özel sürücü yapılandırmalarında varsayılan `PATH` önceliği nedeniyle otomatik devreye girmeyebilir.
> * **Çözüm (Linux / `fish` & `bash`):** `~/.local/bin` dizininin `PATH` içinde olduğundan emin olun (`fish_add_path ~/.local/bin` veya `export PATH="$HOME/.local/bin:$PATH"`).
> * **Manuel Başlatma:** Otomatik seçim çalışmazsa NVIDIA için `__NV_PRIME_RENDER_OFFLOAD=1 __VK_LAYER_NV_optimus=NVIDIA_only mpv video.mkv`, harici AMD GPU için `DRI_PRIME=1 mpv video.mkv` komutunu kullanabilirsiniz.


**Smart Resolution-Aware 4K AI Upscale, Studio Atmosphere v7 & 3D Spatial Audio Plugin for mpv (Linux / Vulkan / NVIDIA & AMD)**

`anime-rtx-pro` is an all-in-one open-source `mpv` plugin designed for anime enthusiasts on Linux. It automatically detects the video resolution (`480p`, `720p`, `1080p`), applies the optimal neural network upscaling chain (`Anime4K` / `ArtCNN` / `CfL`), adds a low-load **ACES Filmic Studio Atmosphere v7** shader, and provides 3-stage **3D Spatial Audio** — with every single shortcut and startup toggle customizable via `.conf`.

---

## Features / Özellikler

* **Smart Resolution Detection (`480p` / `720p` / `1080p`):**
  * **480p (SD — e.g., Classic Anime):** Uses `Anime4K Mode B+B Soft/Denoise` + `CfL_Prediction` to clean compression artifacts and jagged lines without distorting facial details.
  * **720p (HD):** Uses hybrid `Anime4K Mode A+A VL` + `ArtCNN_C4F16` + `Darken_HQ` + `CfL_Prediction` for razor-sharp line art and texture depth.
  * **1080p (Full HD):** Uses `ArtCNN_C4F32` + `Darken_HQ` + `CfL_Prediction` to preserve original studio art without over-thinning lines.
* **Studio Master Atmosphere v7 (`master_atmosphere_v7.glsl`):** Low-load `MAIN` hook shader featuring 16-tap circular specular halation, skin-tone protected vibrance, and OLED shadow depth.
* **3D Spatial Audio & Night Dialogue Mode:** 3-level stereo width expansion (`Light`, `Balanced`, `Wide`) + dynamic range compressor for clear dialogue at night.
* **100% Customizable Keys & Toggles:** Change any keybinding or disable any feature by setting it to `none` in `~/.config/mpv/script-opts/anime_rtx_pro.conf`.

---

## Quick Installation / Hızlı Kurulum

```bash
git clone https://github.com/hasanymc78/anime-rtx-pro-plugin
cd anime-rtx-pro-plugin
chmod +x install.sh
./install.sh
```

> **Auto-Installer / Otomatik Kurulum:** `./install.sh` automatically downloads missing `Anime4K`, `ArtCNN`, and `CfL_Prediction` shaders into `~/.config/mpv/shaders/`.

---

## Default Keybindings / Varsayılan Kısayol Tuşları

| Key / Tuş | Action / İşlev | Config Option / `.conf` Ayarı |
| :--- | :--- | :--- |
| **`7`** | Toggle All Features On/Off (Master Switch) | `key_master_all` |
| **`F5` / `1`** | Auto Resolution 4K Mode (`480p`/`720p`/`1080p`) | `key_res_auto` |
| **`F6` / `F7` / `F8`** | Force `480p` / `720p` / `1080p` Profile | `key_res_480` / `720` / `1080` |
| **`2` / `3`** | Lite Mode (`ArtCNN_C4F16`) / Disable 4K Upscale | `key_res_lite` / `key_res_off` |
| **`F1`** | Toggle Studio Master Atmosphere v7 | `key_atmo` |
| **`8` / `9`** | Toggle 3D Spatial Audio / Cycle 3D Level | `key_3d_audio` / `key_3d_level` |
| **`4` / `5` / `6` / `G`** | Night Dialogue / CAS Sharpness / Color / Film Grain | `key_night_audio` / `cas` / `color` / `grain` |
| **`L` / `N` / `P` / `T` / `0`** | A-B Scene Loop / Next / Prev / On-Top / Status OSD | `key_ab_loop` / `next` / `prev` / `ontop` / `status` |

---

## Configuration / Özelleştirme

Edit `~/.config/mpv/script-opts/anime_rtx_pro.conf` to customize startup defaults or remap keys:

```ini
auto_start=yes
default_res_mode=auto
atmosphere_enabled=yes
spatial_3d_enabled=no
spatial_3d_level=2
key_master_all=7
```

## License / Lisans

Released under the [MIT License](LICENSE).
