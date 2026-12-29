# libre-fdroid-deps

Self-contained offline source-build repository for native graphics, audio, and Caciocavallo runtime dependencies used by LibreLauncher (F-Droid build).

## Pinned Submodules

| Submodule | Upstream | Commit |
|---|---|---|
| `MobileGlues` | `https://github.com/MobileGL-Dev/MobileGlues.git` | `e341beb88fea57e9e4153d36efa0ba1333f77dc0` |
| `LTW` | `https://github.com/MojoLauncher/LTW.git` | `ec0e899247bf79e93159c9e63e01cad2a54449d4` |
| `gl4es` | `https://github.com/PojavLauncherTeam/gl4es.git` | `3d8906d46a93066f21ea01aeaf1a36ec972efd15` |
| `openal-soft` | `https://github.com/kcat/openal-soft.git` | `dc7d7054a5b4f3bec1dc23a42fd616a0847af948` |
| `oboe` | `https://github.com/google/oboe.git` | `b15f5e39c01a7ada306d959e5129620b145fb8b4` |
| `caciocavallo17` | `https://github.com/MojoLauncher/caciocavallo17.git` | `ff22b6c2a88f2a777a14eeb804bd30dd150a66d6` |

## Usage

```bash
git clone --recursive https://github.com/PolskieWin/libre-fdroid-deps.git
cd libre-fdroid-deps
./clean-blobs.sh
./build-fdroid-deps.sh \
  --ndk "${ANDROID_HOME}/ndk/29.0.14206865" \
  --abi arm64-v8a \
  --out-jni out/jni/arm64-v8a \
  --out-cacio out/cacio17 \
  --build-dir _build
```

Use `--only <comma-separated-targets>` to build a subset of targets from: `mobileglues,ltw,gl4es,openal,cacio17`.

## Outputs

- `out/jni/<abi>/libmobileglues.so`
- `out/jni/<abi>/libltw.so`
- `out/jni/<abi>/libgl4es_114.so`
- `out/jni/<abi>/libopenal.so`
- `out/cacio17/cacio-tta.jar`
- `out/cacio17/version`

## License

Wrapper scripts, CMake files, and documentation in this repository are licensed under [LGPL-3.0-only](LICENSE). Submodules retain their respective upstream licenses.
