#!/bin/bash
set -e
START_TIME=$SECONDS
CONF="$HOME/.config/mpv"
SH="$CONF/shaders"
mkdir -p "$CONF/scripts" "$CONF/script-opts" "$SH"
echo "Baslatildi | Tahmini bitme suresi: ~5 sn"
cp -f scripts/anime_rtx_pro.lua "$CONF/scripts/"
cp -f script-opts/anime_rtx_pro.conf "$CONF/script-opts/"
cp -f shaders/*.glsl "$SH/" 2>/dev/null || true

GH="https://github.com"
RAW="https://githubusercontent.com"

if [ ! -f "$SH/Anime4K_Upscale_CNN_x2_VL.glsl" ]; then
    echo "Anime4K v4 indiriliyor..."
    curl -fsSL --max-time 30 "$GH/bloc97/Anime4K/releases/download/v4.0.1/Anime4K_v4.0.zip" -o /tmp/a4k.zip && python3 -m zipfile -e /tmp/a4k.zip "$SH" && rm -f /tmp/a4k.zip || true
fi

for f in ArtCNN_C4F16.glsl ArtCNN_C4F32.glsl; do
    if [ ! -f "$SH/$f" ]; then
        curl -fsSL --max-time 15 "$RAW/Artoriuz/ArtCNN/main/GLSL/$f" -o "$SH/$f" 2>/dev/null || true
    fi
done

if [ ! -f "$SH/CfL_Prediction.glsl" ]; then
    curl -fsSL --max-time 15 "$RAW/Artoriuz/glsl-chroma-from-luma-prediction/main/CfL_Prediction.glsl" -o "$SH/CfL_Prediction.glsl" 2>/dev/null || true
fi

ELAPSED=$((SECONDS - START_TIME))
echo "Kurulum tamamlandi! (Toplam sure: ${ELAPSED} sn)"
