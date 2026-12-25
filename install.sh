#!/bin/bash
set -e
START_TIME=$SECONDS
CONF="$HOME/.config/mpv"
SH="$CONF/shaders"
BIN="$HOME/.local/bin"
APP="$HOME/.local/share/applications"

mkdir -p "$CONF/scripts" "$CONF/script-opts" "$SH" "$BIN" "$APP"
echo "Baslatildi | Tahmini bitme suresi: ~5 sn"

cp -f scripts/anime_rtx_pro.lua "$CONF/scripts/"
cp -f script-opts/anime_rtx_pro.conf "$CONF/script-opts/"
cp -f shaders/*.glsl "$SH/" 2>/dev/null || true

# 1. Akilli GPU Secici Baslatici (~/.local/bin/mpv)
cat << "EOF" > "$BIN/mpv"
#!/bin/bash
REAL_MPV="/usr/bin/mpv"
[ ! -x "$REAL_MPV" ] && REAL_MPV=$(which -a mpv | grep -v "$HOME/.local/bin/mpv" | head -n 1)

if command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi -L >/dev/null 2>&1; then
    export __NV_PRIME_RENDER_OFFLOAD=1
    export __VK_LAYER_NV_optimus=NVIDIA_only
    export __GLX_VENDOR_LIBRARY_NAME=nvidia
    exec "$REAL_MPV" --vo=gpu-next --gpu-api=vulkan --hwdec=nvdec-copy "$@"
elif [ "$(lspci | grep -iE "VGA|3D|Display" | grep -i "AMD" | wc -l)" -ge 2 ]; then
    export DRI_PRIME=1
    exec "$REAL_MPV" --vo=gpu-next --gpu-api=vulkan --hwdec=vaapi "$@"
else
    exec "$REAL_MPV" --vo=gpu-next --gpu-api=vulkan --hwdec=auto-safe "$@"
fi
EOF
chmod +x "$BIN/mpv"

# 2. Masaustu / Dosya Yoneticisi Kisayolu (Cift tiklamada da en guclu GPU kullanilir)
cat << EOF > "$APP/mpv-anime-pro.desktop"
[Desktop Entry]
Type=Application
Name=MPV Anime RTX Pro (Auto Strongest GPU)
Comment=Automatic Strongest GPU + 4K AI Upscale Anime Player
Exec=$BIN/mpv %U
Icon=mpv
Terminal=false
Categories=AudioVideo;Video;Player;TV;
MimeType=video/x-matroska;video/mp4;video/webm;video/avi;video/x-msvideo;video/quicktime;video/mpeg;
EOF

# 3. Shader paketlerini otomatik indir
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
echo "Kurulum tamamlandi! En guclu GPU otomatik secimi aktif. (Toplam sure: ${ELAPSED} sn)"
