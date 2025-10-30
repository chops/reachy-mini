# Reachy Mini MuJoCo Simulation - Docker Setup

Run the Reachy Mini robot simulation in Docker on **Windows**, **macOS**, or **Linux** with a 3D viewer accessible via your web browser!

## 🚀 Quick Start

### Prerequisites

1. **Docker Desktop** installed:
   - **Windows:** https://docs.docker.com/desktop/install/windows-install/
   - **macOS:** https://docs.docker.com/desktop/install/mac-install/
   - **Linux/NixOS:** See platform-specific instructions below

2. **Git** and **Git LFS**:
   ```bash
   # Windows: Download from https://git-scm.com/download/win
   # macOS
   brew install git git-lfs

   # Linux (Ubuntu/Debian)
   sudo apt install git git-lfs
   ```

### Installation Steps

```bash
# 1. Clone the repository
git clone https://github.com/pollen-robotics/reachy_mini
cd reachy_mini

# 2. Initialize Git LFS and pull model files
git lfs install
git lfs pull

# 3. Build the Docker image (takes 5-10 minutes first time)
docker-compose --profile vnc build

# 4. Start the simulation
docker-compose --profile vnc up
```

### Access the Simulation

Once the container is running, open your web browser to:

- **🌐 3D Viewer (VNC):** http://localhost:6080
  - Click "Connect" button
  - You'll see the robot in MuJoCo 3D environment
  - Click and drag to rotate camera
  - Scroll to zoom

- **🎛️ Web Dashboard:** http://localhost:8000
  - Control robot movements
  - Monitor status

- **📚 API Documentation:** http://localhost:8000/docs
  - Interactive API explorer

---

## 🖥️ Platform-Specific Instructions

### Windows

1. **Install Docker Desktop for Windows**
   - Download: https://docs.docker.com/desktop/install/windows-install/
   - Requires Windows 10/11 Pro, Enterprise, or Education
   - WSL2 will be installed automatically

2. **Install Git for Windows** (includes Git LFS)
   - Download: https://git-scm.com/download/win

3. **Clone and run:**
   ```powershell
   git clone https://github.com/pollen-robotics/reachy_mini
   cd reachy_mini
   git lfs install
   git lfs pull
   docker-compose --profile vnc build
   docker-compose --profile vnc up
   ```

4. **Access:** http://localhost:6080

### macOS

1. **Install Docker Desktop for Mac**
   - Download: https://docs.docker.com/desktop/install/mac-install/
   - Works on both Intel and Apple Silicon

2. **Install Git and Git LFS:**
   ```bash
   brew install git git-lfs
   ```

3. **Clone and run:**
   ```bash
   git clone https://github.com/pollen-robotics/reachy_mini
   cd reachy_mini
   git lfs install
   git lfs pull
   docker-compose --profile vnc build
   docker-compose --profile vnc up
   ```

4. **Access:** http://localhost:6080

### Linux (Ubuntu/Debian)

1. **Install Docker Engine:**
   ```bash
   # Install Docker
   curl -fsSL https://get.docker.com -o get-docker.sh
   sudo sh get-docker.sh

   # Add your user to docker group (to run without sudo)
   sudo usermod -aG docker $USER

   # Log out and back in for group changes to take effect

   # Install Docker Compose
   sudo apt install docker-compose-plugin
   ```

2. **Install Git LFS:**
   ```bash
   sudo apt install git-lfs
   ```

3. **Clone and run:**
   ```bash
   git clone https://github.com/pollen-robotics/reachy_mini
   cd reachy_mini
   git lfs install
   git lfs pull
   docker-compose --profile vnc build
   docker-compose --profile vnc up
   ```

4. **Access:** http://localhost:6080

### NixOS

1. **Install Docker declaratively** (add to your system configuration):
   ```nix
   # In your configuration.nix or appropriate module:
   virtualisation.docker = {
     enable = true;
     enableOnBoot = true;
   };

   # Add your user to docker group
   users.users.youruser.extraGroups = [ "docker" ];
   ```

2. **Rebuild your system:**
   ```bash
   sudo nixos-rebuild switch
   ```

3. **Log out and back in**, then:
   ```bash
   cd /path/to/reachy_mini

   # Use the Nix devenv for development (already set up!)
   # OR use Docker for cross-platform testing:
   docker-compose --profile vnc build
   docker-compose --profile vnc up
   ```

4. **Access:** http://localhost:6080

**Note:** NixOS users already have a native devenv setup! See `NIX_SETUP.md` for the declarative NixOS approach. Use Docker only if you need to test cross-platform compatibility.

---

## 🎮 Controlling the Robot

### Method 1: Web Dashboard
1. Open http://localhost:8000
2. Use the UI controls to:
   - Turn motors on/off
   - Move the head
   - Control antennas
   - View real-time state

### Method 2: REST API (curl)
```bash
# Move the head
curl -X POST http://localhost:8000/api/move/goto \
  -H "Content-Type: application/json" \
  -d '{"head": {"x": 0, "y": 0, "z": 0.02, "roll": 0.5, "pitch": 0.1, "yaw": 0.2}, "duration": 3.0}'

# Move antennas
curl -X POST http://localhost:8000/api/move/goto \
  -H "Content-Type: application/json" \
  -d '{"antennas": [60, -60], "duration": 2.0}'

# Get current state
curl http://localhost:8000/api/state/full
```

### Method 3: Python SDK
```python
from reachy_mini import ReachyMini
from reachy_mini.utils import create_head_pose

# Connect to Docker container
with ReachyMini(host="localhost") as robot:
    # Move the head
    pose = create_head_pose(z=10, roll=15, degrees=True, mm=True)
    robot.goto_target(head=pose, duration=2.0)

    # Move antennas
    robot.goto_target(antennas=[45, -45], duration=1.5)
```

---

## 📦 Docker Commands Reference

### Start Simulation
```bash
# Start with logs in foreground
docker-compose --profile vnc up

# Start in background (detached)
docker-compose --profile vnc up -d

# View logs
docker-compose logs -f
```

### Stop Simulation
```bash
# Stop (press Ctrl+C if running in foreground)
# Or if running in background:
docker-compose down
```

### Rebuild After Changes
```bash
# Rebuild the image
docker-compose --profile vnc build --no-cache

# Rebuild and restart
docker-compose --profile vnc up --build
```

### Clean Up
```bash
# Stop and remove containers
docker-compose down

# Remove images
docker-compose down --rmi all

# Remove everything including volumes
docker-compose down -v --rmi all

# Clean up all Docker resources (use with caution!)
docker system prune -a
```

---

## 🛠️ Troubleshooting

### "Cannot connect to the Docker daemon"
- **Windows/Mac:** Open Docker Desktop application
- **Linux:** Start Docker service: `sudo systemctl start docker`

### "Port 8000 already in use"
```bash
# Find what's using the port
# Windows
netstat -ano | findstr :8000

# Mac/Linux
lsof -i :8000

# Kill the process or change the port in docker-compose.yml
```

### VNC viewer shows black screen
- Wait 30-60 seconds for X server to initialize
- Check logs: `docker-compose logs`
- Try refreshing the browser page

### "Error: git-lfs pull failed"
```bash
# Install Git LFS
git lfs install

# Try pulling again
git lfs pull

# Or clone with LFS from scratch
git lfs clone https://github.com/pollen-robotics/reachy_mini
```

### Docker build is slow
- First build takes 10-15 minutes (normal)
- Subsequent builds are faster (uses cache)
- Make sure you have good internet connection
- Consider increasing Docker memory (Docker Desktop settings)

### Robot movements are laggy
- The VNC viewer runs at ~25 FPS (normal)
- Close other applications to free resources
- Consider using the web dashboard (http://localhost:8000) instead

---

## 💾 System Requirements

### Minimum
- **RAM:** 4GB available
- **Disk:** 5GB free space
- **CPU:** Dual-core processor
- **OS:** Windows 10+, macOS 10.15+, or modern Linux
- **Internet:** For initial download (~2GB)

### Recommended
- **RAM:** 8GB+
- **CPU:** Quad-core or better
- **Disk:** 10GB+ free space
- **Display:** 1920x1080 or higher

---

## 📁 What Gets Installed?

- **Docker images:** ~1.8GB
  - Ubuntu 22.04 base
  - Python 3.10 + all dependencies
  - MuJoCo 3.3.0 + OpenGL libraries
  - VNC + noVNC servers
- **Git LFS files:** ~200MB
  - 3D mesh files (.stl)
  - Scene textures
- **Total:** ~2.5GB download, ~6GB disk space

---

## 🔒 Security Notes

- The simulation runs in an isolated Docker container
- Ports 8000, 5900, and 6080 are exposed to localhost only
- VNC has no password (use only on trusted networks)
- For production use, add authentication to the VNC server

---

## 🚦 Alternative: Headless Mode

If you don't need the 3D viewer, use headless mode:

```bash
# Build headless image (smaller, faster)
docker-compose --profile headless build

# Run headless
docker-compose --profile headless up

# Access only via:
# - Dashboard: http://localhost:8000
# - API: http://localhost:8000/docs
```

---

## 📝 Daily Usage Summary

```bash
# Morning: Start simulation
cd ~/reachy_mini
docker-compose --profile vnc up -d

# Work: Control robot
# - Browser: http://localhost:6080
# - Dashboard: http://localhost:8000
# - Python: from reachy_mini import ReachyMini

# Evening: Stop simulation
docker-compose down
```

---

## 🆘 Getting Help

- **Issues:** https://github.com/pollen-robotics/reachy_mini/issues
- **Documentation:** https://docs.pollen-robotics.com/
- **Community:** [Link to Discord/Forum if available]

---

## ⚙️ Advanced: Using Makefile

For convenience, use the included Makefile:

```bash
# Build
make docker-build-vnc

# Run
make docker-run-vnc

# Run in background
make docker-run-vnc-detached

# Stop
make docker-stop

# Clean up
make docker-clean

# View all commands
make help
```

---

**Happy Simulating! 🤖✨**
