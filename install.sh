#!/bin/bash
set -e
export GIT_TERMINAL_PROMPT=0
START_TIME=$SECONDS
CONF="$HOME/.config/mpv"
SH="$CONF/shaders"
mkdir -p "$CONF/scripts" "$CONF/script-opts" "$SH"
echo "Baslatildi | Tahmini bitme suresi: ~45-60 sn"
echo "[1/4] Eklenti dosyalari kopyalaniyor... (Tahmini kalan: ~45 sn)"
cp -f scripts/anime_rtx_pro.lua "$CONF/scripts/"
cp -f script-opts/anime_rtx_pro.conf "$CONF/script-opts/"
cp -f shaders/*.glsl "$SH/" 2>/dev/null || true
GH="https://github.com"
echo "[2/4] Anime4K kontrol ediliyor... (Tahmini kalan: ~35 sn)"
if [ ! -f "$SH/Anime4K_Upscale_CNN_x2_VL.glsl" ]; then
    curl -fsSL --max-time 45 "$GH/bloc97/Anime4K/releases/download/v4.0.1/Anime4K_v4.0.zip" -o /tmp/a4k.zip && python3 -m zipfile -e /tmp/a4k.zip "$SH" && rm -f /tmp/a4k.zip || true
fi
echo "[3/4] ArtCNN kontrol ediliyor... (Tahmini kalan: ~20 sn)"
if [ ! -f "$SH/ArtCNN_C4F32.glsl" ]; then
    rm -rf /tmp/artcnn && timeout 45 git clone --depth 1 "$GH/Artoriuz/ArtCNN.git" /tmp/artcnn 2>/dev/null && find /tmp/artcnn -name "*.glsl" -exec cp {} "$SH/" \; && rm -rf /tmp/artcnn || true
fi
echo "[4/4] CfL_Prediction kontrol ediliyor... (Tahmini kalan: ~10 sn)"
if [ ! -f "$SH/CfL_Prediction.glsl" ]; then
    rm -rf /tmp/cfl && timeout 45 git clone --depth 1 "$GH/Artoriuz/glsl-chroma-from-luma-prediction.git" /tmp/cfl 2>/dev/null && find /tmp/cfl -name "*.glsl" -exec cp {} "$SH/" \; && rm -rf /tmp/cfl || true
fi
ELAPSED=$((SECONDS - START_TIME))
echo "Kurulum tamamlandi! (Toplam sure: ${ELAPSED} sn)"
