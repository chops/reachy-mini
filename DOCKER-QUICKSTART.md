# 🚀 Reachy Mini Docker Quick Start

**Get the robot simulation running in 5 minutes!**

## Prerequisites
- Docker Desktop installed
- Git + Git LFS installed

## Setup (First Time Only)

```bash
# 1. Clone
git clone https://github.com/pollen-robotics/reachy_mini
cd reachy_mini

# 2. Get model files
git lfs install && git lfs pull

# 3. Build (takes ~10 minutes)
docker-compose --profile vnc build
```

## Run Every Time

```bash
# Start
docker-compose --profile vnc up

# Access in browser:
# → 3D Viewer: http://localhost:6080
# → Dashboard: http://localhost:8000

# Stop (Ctrl+C or)
docker-compose down
```

## Control Robot

```bash
# Move head
curl -X POST http://localhost:8000/api/move/goto \
  -H "Content-Type: application/json" \
  -d '{"head": {"x": 0, "y": 0, "z": 0.02, "roll": 0.5, "pitch": 0, "yaw": 0}, "duration": 3.0}'

# Move antennas
curl -X POST http://localhost:8000/api/move/goto \
  -H "Content-Type: application/json" \
  -d '{"antennas": [60, -60], "duration": 2.0}'
```

## Makefile Shortcuts

```bash
make setup              # First-time setup
make docker-run-vnc     # Run with 3D viewer
make docker-stop        # Stop containers
make help               # Show all commands
```

---

**Full documentation:** See [DOCKER-README.md](DOCKER-README.md)
