# FANSTAR — 3D Creator Life & Agency Simulator

FANSTAR is a 3D life-simulation and creator-agency management game built with Godot 4.3, targeting Android first.

## Project layout

The playable Godot project is in `godot_project/`.

## Current systems

- Third-person player controller and camera
- Touch controls and virtual joystick
- Character creator and modular character support
- City plaza and starter apartment scenes
- Creator content, missions, agency and economy managers
- Save/settings/audio/localization managers
- Turkish and English localization

## Development

Open `godot_project/project.godot` with Godot 4.3.

The Android export workflow is under **Actions → Android APK (debug)**. It creates a test APK artifact. A signed Play Store AAB will be configured separately after release signing credentials are securely configured in GitHub Secrets.

## Status

Early development. Systems and scenes must be tested in Godot and on physical Android devices before being considered production-ready.
