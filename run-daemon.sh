#!/usr/bin/env bash
export LD_LIBRARY_PATH="/nix/store/gjrwvras49maxggxdacli3i495lsggbx-portaudio-190700_20210406/lib:/nix/store/$(ls /nix/store/ | grep -m1 '^.*-glib-')/lib:/nix/store/$(ls /nix/store/ | grep -m1 '^.*-libGL-')/lib:$LD_LIBRARY_PATH"
exec .devenv/state/venv/bin/python -m reachy_mini.daemon.app.main "$@"
