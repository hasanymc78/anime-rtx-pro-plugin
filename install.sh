#!/bin/bash
set -e
export GIT_TERMINAL_PROMPT=0
CONF="$HOME/.config/mpv"
SH="$CONF/shaders"
mkdir -p "$CONF/scripts" "$CONF/script-opts" "$SH"
cp -f scripts/anime_rtx_pro.lua "$CONF/scripts/"
cp -f script-opts/anime_rtx_pro.conf "$CONF/script-opts/"
cp -f shaders/*.glsl "$SH/" 2>/dev/null || true
GH="https://github.com"
if [ ! -f "$SH/Anime4K_Upscale_CNN_x2_VL.glsl" ]; then
    curl -fsSL --max-time 45 "$GH/bloc97/Anime4K/releases/download/v4.0.1/Anime4K_v4.0.zip" -o /tmp/a4k.zip && python3 -m zipfile -e /tmp/a4k.zip "$SH" && rm -f /tmp/a4k.zip || true
fi
if [ ! -f "$SH/ArtCNN_C4F32.glsl" ]; then
    rm -rf /tmp/artcnn && timeout 45 git clone --depth 1 "$GH/Artoriuz/ArtCNN.git" /tmp/artcnn 2>/dev/null && find /tmp/artcnn -name "*.glsl" -exec cp {} "$SH/" \; && rm -rf /tmp/artcnn || true
fi
if [ ! -f "$SH/CfL_Prediction.glsl" ]; then
    rm -rf /tmp/cfl && timeout 45 git clone --depth 1 "$GH/Artoriuz/glsl-chroma-from-luma-prediction.git" /tmp/cfl 2>/dev/null && find /tmp/cfl -name "*.glsl" -exec cp {} "$SH/" \; && rm -rf /tmp/cfl || true
fi
echo "Kurulum tamamlandi!"
