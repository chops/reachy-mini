#!/bin/bash
# Docker entrypoint script for Reachy Mini MuJoCo simulation with VNC

set -e

echo "🤖 Starting Reachy Mini MuJoCo Simulation Environment"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Start virtual display (Xvfb)
echo "📺 Starting virtual display (Xvfb)..."
# Clean up any stale X lock files
rm -f /tmp/.X99-lock /tmp/.X11-unix/X99 2>/dev/null || true
# Kill any existing Xvfb on display 99
pkill -f "Xvfb :99" 2>/dev/null || true
sleep 1

Xvfb :99 -screen 0 1280x720x24 -ac +extension GLX +render -noreset &
XVFB_PID=$!
export DISPLAY=:99

# Wait for X server to be ready
sleep 2

# Verify X server is running
if ! xdpyinfo -display :99 >/dev/null 2>&1; then
    echo "❌ ERROR: X server failed to start"
    exit 1
fi
echo "✅ Virtual display ready"

# Start window manager (Fluxbox)
echo "🪟 Starting window manager..."
fluxbox &
FLUXBOX_PID=$!
sleep 1
echo "✅ Window manager ready"

# Start VNC server
echo "🖥️  Starting VNC server on port 5900..."
x11vnc -display :99 -nopw -forever -shared -rfbport 5900 &
VNC_PID=$!
sleep 2
echo "✅ VNC server ready"

# Start noVNC (web-based VNC client)
echo "🌐 Starting noVNC web interface on port 6080..."
websockify --web /usr/share/novnc 6080 localhost:5900 &
NOVNC_PID=$!
sleep 2
echo "✅ noVNC ready at http://localhost:6080/vnc.html"

# Comment out audio import and references to prevent errors
if [ -f /app/src/reachy_mini/daemon/backend/abstract.py ]; then
    echo "🔧 Configuring audio settings..."
    # Comment out audio import
    sed -i '31s/^/# /' /app/src/reachy_mini/daemon/backend/abstract.py || true
    # Comment out audio initialization
    sed -i '162s/^/        # /' /app/src/reachy_mini/daemon/backend/abstract.py || true
    # Comment out all audio.play_sound calls
    sed -i 's/self\.audio\.play_sound/# self.audio.play_sound/g' /app/src/reachy_mini/daemon/backend/abstract.py || true
    echo "✅ Audio configuration complete"
fi

# Display access information
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✨ Reachy Mini Simulation Ready!"
echo ""
echo "📍 Access Points:"
echo "   🌐 3D Viewer (Browser):  http://localhost:6080/vnc.html"
echo "   🎛️  Web Dashboard:        http://localhost:8000"
echo "   📚 API Documentation:    http://localhost:8000/docs"
echo "   🔌 VNC Direct:           vnc://localhost:5900"
echo ""
echo "💡 Tip: Open http://localhost:6080/vnc.html in your browser to see the 3D robot!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Start Reachy Mini daemon
echo "🚀 Starting Reachy Mini daemon..."
cd /app

# Trap signals to gracefully shutdown
trap 'echo "🛑 Shutting down..."; kill $XVFB_PID $FLUXBOX_PID $VNC_PID $NOVNC_PID 2>/dev/null; exit 0' SIGTERM SIGINT

# Start the daemon (runs in foreground)
exec reachy-mini-daemon --sim --scene minimal --no-localhost-only
