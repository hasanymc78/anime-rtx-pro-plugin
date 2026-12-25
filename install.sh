#!/bin/bash
set -e
START_TIME=$SECONDS
CONF="$HOME/.config/mpv"
SH="$CONF/shaders"
mkdir -p "$CONF/scripts" "$CONF/script-opts" "$SH"
echo "Baslatildi | Tahmini bitme suresi: ~2 sn"
cp -f scripts/anime_rtx_pro.lua "$CONF/scripts/"
cp -f script-opts/anime_rtx_pro.conf "$CONF/script-opts/"
cp -f shaders/*.glsl "$SH/" 2>/dev/null || true
ELAPSED=$((SECONDS - START_TIME))
echo "Kurulum tamamlandi! (Toplam sure: ${ELAPSED} sn)"
