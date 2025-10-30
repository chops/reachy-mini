# Reachy Mini MuJoCo Simulation - NixOS Setup

This repository now includes a fully declarative NixOS/devenv development environment for running the Reachy Mini robot in MuJoCo simulation.

## ✅ What's Included

- **Python 3.10** with virtual environment
- **MuJoCo 3.3.0** physics engine with OpenGL rendering
- **All system dependencies**: OpenGL, GLFW, GLEW, GLib
- **Development tools**: pytest, ruff, mypy, pre-commit, placo
- **Automatic environment activation** via direnv

## 🚀 Quick Start

### 1. Initial Setup (One Time)

The environment activates automatically when you `cd` into this directory (via direnv). If this is your first time:

```bash
cd /home/nixos/src/reachy_mini
direnv allow  # Grant permission for automatic activation
```

The environment will build (takes ~1-2 minutes first time) and activate automatically.

### 2. Install Reachy Mini Package

```bash
pip install -e .[mujoco,dev]
```

This installs the reachy-mini package in editable mode with MuJoCo and development dependencies.

### 3. Launch the Simulation

```bash
reachy-mini-daemon --sim
```

For headless mode (no GUI):
```bash
reachy-mini-daemon --sim --headless
```

Access the web dashboard at: **http://localhost:8000**

## 📂 Files Added

- **`devenv.nix`** - Declarative environment specification
- **`devenv.lock`** - Lock file for reproducible builds
- **`.envrc`** - Direnv configuration for automatic activation
- **`NIX_SETUP.md`** - This documentation

##  Known Issue: Audio/PortAudio

The `sounddevice` Python package currently cannot find the PortAudio library due to how CFFI builds and caches library lookups. This affects audio functionality.

**Status**: Audio is non-functional but doesn't prevent the simulation from running.

**Workaround** (if needed):
The quickest solution is to comment out audio imports in `src/reachy_mini/daemon/backend/abstract.py:31` temporarily, or wait for the proper fix below.

**Proper Fix** (TODO):
Use one of these approaches:
1. Build a proper Nix package derivation for reachy-mini with `autoPatchelfHook`
2. Use `poetry2nix` or `pyproject-build-systems` to build the package properly
3. Create an FHS environment with `buildFHSUserEnv`
4. Use a NixOS overlay to patch the sounddevice package

## 🔧 Environment Details

### System Packages Provided

```nix
- OpenGL: libGL, libGLU, libglvnd, glew, glfw
- X11: libX11, libXext, libXrender, libXrandr, libXi, libXcursor, libXinerama
- Audio: portaudio, alsa-lib (not fully integrated yet)
- Build tools: gcc, pkg-config, pre-commit
- VCS: git-lfs
```

### Python Packages Installed

See `devenv.nix` for the complete list in `venv.requirements`.

### Environment Variables

- `MUJOCO_GL=glfw` - Use GLFW for OpenGL rendering
- `LD_LIBRARY_PATH` - Set to include all necessary shared libraries

## 📖 Usage Examples

### Run with GUI (requires X11/Wayland)
```bash
reachy-mini-daemon --sim --scene minimal
```

### Run Headless
```bash
reachy-mini-daemon --sim --headless
```

### Use the Python SDK
```python
from reachy_mini import ReachyMini
from reachy_mini.utils import create_head_pose

with ReachyMini() as robot:
    pose = create_head_pose(z=10, roll=15, degrees=True, mm=True)
    robot.goto_target(head=pose, duration=2.0)
```

### Run Tests
```bash
pytest -vv
```

## 🔄 Updating the Environment

If you modify `devenv.nix`:

```bash
direnv reload  # Rebuild the environment
```

## 🐛 Troubleshooting

### Environment not loading
```bash
cd /home/nixos/src/reachy_mini
direnv allow
```

### Python not found
The environment should activate automatically. If not, manually reload:
```bash
direnv reload
```

### MuJoCo rendering issues
Try different rendering backends:
```bash
export MUJOCO_GL=osmesa  # Software rendering (no GPU)
export MUJOCO_GL=egl     # Hardware-accelerated headless
export MUJOCO_GL=glfw    # Standard OpenGL (default)
```

### Package installation fails
Make sure you're in the project directory where the environment is active:
```bash
cd /home/nixos/src/reachy_mini
which python  # Should show .devenv/state/venv/bin/python
```

## 🏗️ How It Works

This setup uses [devenv](https://devenv.sh/) to create a reproducible development environment:

1. **`devenv.nix`** declares all system and Python dependencies
2. **`devenv.lock`** pins exact versions for reproducibility
3. **direnv** automatically activates/deactivates the environment when you enter/leave the directory
4. **Python venv** is managed by devenv and includes all pip packages

Everything is declarative and version-controlled, making it easy for other contributors to get the exact same environment.

## 🔮 Future Improvements

- [ ] Fix PortAudio library discovery for audio support
- [ ] Add flake.nix for additional NixOS integration
- [ ] Create Docker image build via Nix
- [ ] Add CI/CD integration with Nix builds
- [ ] Package reachy-mini as a proper Nix derivation

## 📚 Additional Resources

- [devenv Documentation](https://devenv.sh/)
- [MuJoCo Documentation](https://mujoco.readthedocs.io/)
- [Reachy Mini Documentation](./docs/)
- [NixOS Manual](https://nixos.org/manual/nixos/stable/)
