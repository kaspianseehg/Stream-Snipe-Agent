#!/bin/bash
# ============================================
# SSA QuickSync Verification Script
# Checks if Intel QuickSync is available and working
# ============================================

echo "=============================================="
echo "   SSA Intel QuickSync Verification"
echo "=============================================="
echo ""

# Check if running inside Docker or on host
if [ -f /.dockerenv ]; then
    echo "Running inside Docker container..."
    DOCKER_MODE=true
else
    echo "Running on host system..."
    DOCKER_MODE=false
fi

echo ""
echo "=== 1. Checking for Intel GPU ==="
if lspci | grep -i "VGA.*Intel" > /dev/null 2>&1; then
    echo "✅ Intel GPU detected"
    lspci | grep -i "VGA.*Intel"
else
    echo "❌ No Intel GPU found. QuickSync requires Intel CPU with integrated graphics."
    exit 1
fi

echo ""
echo "=== 2. Checking /dev/dri devices ==="
if [ -d /dev/dri ]; then
    echo "✅ /dev/dri directory exists"
    ls -la /dev/dri/
else
    echo "❌ /dev/dri not found. QuickSync hardware not accessible."
    exit 1
fi

echo ""
echo "=== 3. Checking for render node ==="
if [ -e /dev/dri/renderD128 ]; then
    echo "✅ renderD128 found (QuickSync capable)"
else
    echo "⚠️  renderD128 not found. Trying renderD129..."
    if [ -e /dev/dri/renderD129 ]; then
        echo "✅ renderD129 found"
    else
        echo "❌ No render node found. QuickSync may not be available."
    fi
fi

echo ""
echo "=== 4. Testing FFmpeg QSV support ==="
if command -v ffmpeg &> /dev/null; then
    if ffmpeg -hwaccels 2>/dev/null | grep -q "qsv"; then
        echo "✅ FFmpeg supports QSV hardware acceleration"
    else
        echo "❌ FFmpeg does not have QSV support in this build."
        echo "   Try using the jrottenberg/ffmpeg image with QSV support."
    fi
else
    echo "⚠️  FFmpeg not found on host. Checking inside Docker..."
fi

echo ""
echo "=== 5. Quick Test (Optional) ==="
echo "You can test QuickSync encoding with this command:"
echo ""
echo "ffmpeg -hwaccel qsv -i input.mp4 -c:v h264_qsv -preset veryfast output.mp4"
echo ""

echo "=============================================="
echo "Verification complete."
echo "If you see ✅ above, QuickSync should work with SSA."
echo "Set ENCODER=qsv in your .env file and restart."
echo "=============================================="
