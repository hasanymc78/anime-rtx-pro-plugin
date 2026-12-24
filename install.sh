#!/bin/bash
set -e
CONF="/home/hasanymc78/.config/mpv"
mkdir -p "/scripts" "/script-opts" "/shaders"
cp -f scripts/anime_rtx_pro.lua "/scripts/"
cp -f script-opts/anime_rtx_pro.conf "/script-opts/"
cp -f shaders/*.glsl "/shaders/" 2>/dev/null || true
echo "Kurulum tamamlandi!"
