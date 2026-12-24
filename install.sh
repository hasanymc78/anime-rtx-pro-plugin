#!/bin/bash
set -e

CONF="$HOME/.config/mpv"
SH="$CONF/shaders"
mkdir -p "$CONF/scripts" "$CONF/script-opts" "$SH"

echo "1/4: anime-rtx-pro eklenti dosyalari kopyalaniyor..."
cp -f scripts/anime_rtx_pro.lua "$CONF/scripts/"
cp -f script-opts/anime_rtx_pro.conf "$CONF/script-opts/"
cp -f shaders/*.glsl "$SH/" 2>/dev/null || true

GH_BASE="https://github.com"

echo "2/4: Anime4K v4 shaderlari kontrol ediliyor..."
if [ ! -f "$SH/Anime4K_Upscale_CNN_x2_VL.glsl" ]; then
    if curl -fsSL "${GH_BASE}/bloc97/Anime4K/releases/download/v4.0.1/Anime4K_v4.0.zip" -o /tmp/a4k_v4.zip; then
        python3 -c 'import zipfile, os; zipfile.ZipFile("/tmp/a4k_v4.zip").extractall(os.path.expanduser("~/.config/mpv/shaders"))'
        rm -f /tmp/a4k_v4.zip
    else
        echo "Uyari: Anime4K otomatik indirilemedi, manuel olarak ~/.config/mpv/shaders/ icine ekleyebilirsiniz."
    fi
fi

echo "3/4: ArtCNN shaderlari kontrol ediliyor..."
if [ ! -f "$SH/ArtCNN_C4F32.glsl" ]; then
    rm -rf /tmp/artcnn_pkg
    if git clone --depth 1 "${GH_BASE}/Artoriuz/ArtCNN.git" /tmp/artcnn_pkg 2>/dev/null; then
        find /tmp/artcnn_pkg -name "*.glsl" -exec cp {} "$SH/" \;
        rm -rf /tmp/artcnn_pkg
    else
        echo "Uyari: ArtCNN otomatik indirilemedi."
    fi
fi

echo "4/4: CfL_Prediction shaderi kontrol ediliyor..."
if [ ! -f "$SH/CfL_Prediction.glsl" ]; then
    rm -rf /tmp/cfl_pkg
    if git clone --depth 1 "${GH_BASE}/Artoriuz/glsl-chroma-from-luma-prediction.git" /tmp/cfl_pkg 2>/dev/null; then
        find /tmp/cfl_pkg -name "*.glsl" -exec cp {} "$SH/" \;
        rm -rf /tmp/cfl_pkg
    else
        echo "Uyari: CfL_Prediction otomatik indirilemedi."
    fi
fi

echo "✅ Kurulum tamamlandi! Ayarlar: ~/.config/mpv/script-opts/anime_rtx_pro.conf"
