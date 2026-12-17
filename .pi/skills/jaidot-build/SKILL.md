---
name: jaidot-build
description: Build Jaidot (Godot 4.8 fork) binaries for Windows, Android, and Web, copy editor/export templates into ball-mover/engine/, and install Android editor APK via adb. Use when building Jaidot, updating export templates, or deploying to phone.
---

# Jaidot Build & Deploy

Paths resolve relative to this skill folder (`<repo>/.pi/skills/jaidot-build/`), so the engine repo root is `..\..\..` from here. Scripts below already do this — no need to cd or pass paths unless overriding.

Overrides (env vars, all optional):
- `REPO_ROOT` — engine repo root (defaults to 3 levels up from the scripts)
- `EMSDK` — Emscripten dir containing `emsdk_env.bat` (or put `emsdk_env.bat` on PATH)
- `TEMPLATE_DEST` / 1st arg of `copy-templates.bat` — where templates get copied (defaults to ball-mover `engine/`)

General rules:
- Pass `-j<core count>` to `scons` (build-all.bat computes this itself via PowerShell).
- Give `scons` enough timeout (120–360s for full/web builds); killing `scons` mid-run prevents `.sconsign.dblite` from saving and forces a recompile next run.

## Scripts (in this skill folder)

- `build-all.bat` — full build: Windows editor+templates, Android templates+editor APKs, Web templates. Resolves repo root itself; calls `emsdk_env.bat` for web if `EMSDK` is set or it's on PATH. Run: `cmd //c "<skill-dir>\build-all.bat"`
- `copy-templates.bat [dest]` — copies `<repo>/bin/` outputs into `<dest>` and `<dest>\export_templates`. Run: `cmd //c "<skill-dir>\copy-templates.bat" "<dest>"` (or set `TEMPLATE_DEST`)

Exact scons invocations live in `build-all.bat` (one per target, with flags). Read it when you need a single target instead of the full build — don't duplicate the commands here.

Install Android editor on attached device (`adb devices` to check):

```bash
adb install -r bin/android_editor_builds/android_editor-android-debug.apk
```

## Copy Templates & Verify

Close the Windows Godot editor if `godot.windows.editor.x86_64.exe` needs overwriting, then run:

```bash
cmd //c "<skill-dir>\copy-templates.bat" "<project-dir>/engine"
```

Verify MD5 hashes between `bin/` and the destination (and `export_templates/`).

## Gotchas

- `scons` prints `INFO: Time elapsed` even on failure — check exit code and error lines.
- After GLSL / shader compiler changes, delete `%APPDATA%/Jaidot/app_userdata/BallMover/shader_cache` before testing.