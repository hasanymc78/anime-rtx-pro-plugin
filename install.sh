#!/bin/bash
set -e
START_TIME=$SECONDS
CONF="$HOME/.config/mpv"
SH="$CONF/shaders"
CACHE="$HOME/.cache/mpv-shaders"
BIN="$HOME/.local/bin"
APP="$HOME/.local/share/applications"

mkdir -p "$CONF/scripts" "$CONF/script-opts" "$SH" "$CACHE" "$BIN" "$APP"
echo "Starting installation | Estimated time: ~5 sec"

cp -f scripts/anime_rtx_pro.lua "$CONF/scripts/"
cp -f script-opts/anime_rtx_pro.conf "$CONF/script-opts/"
cp -f shaders/*.glsl "$SH/" 2>/dev/null || true

if [ ! -f "$CONF/mpv.conf" ]; then
cat << EOF > "$CONF/mpv.conf"
vo=gpu-next
gpu-api=vulkan
vulkan-async-compute=yes
vulkan-async-transfer=yes
vulkan-queue-count=3
profile=high-quality
gpu-shader-cache=yes
gpu-shader-cache-dir="$CACHE"
scale=ewa_lanczossharp
cscale=ewa_lanczossoft
dscale=mitchell
linear-downscaling=no
scale-antiring=0.85
cscale-antiring=0.85
correct-downscaling=yes
sigmoid-upscaling=yes
dither-depth=auto
dither=fruit
deband=yes
deband-iterations=3
deband-threshold=40
deband-range=20
deband-grain=28
interpolation=no
cache=yes
demuxer-max-bytes=1024M
demuxer-readahead-secs=60
hr-seek=yes
EOF
fi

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

GH="https://github.com"
RAW="https://raw.githubusercontent.com"

if [ ! -f "$SH/Anime4K_Upscale_CNN_x2_VL.glsl" ]; then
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
echo "3/4 TAMAM: Kurulum tamamlandi! (Sure: ${ELAPSED}s)"
