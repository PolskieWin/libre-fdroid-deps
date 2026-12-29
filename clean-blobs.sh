#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(realpath "$(dirname "$0")")"

# Remove non-source test/reference/media directories from submodule trees.
shopt -s nullglob
rm -rf \
  "${ROOT_DIR}/MobileGlues/MobileGlues-cpp/3rdparty/perfetto" \
  "${ROOT_DIR}/MobileGlues/MobileGlues-cpp/3rdparty/SPIRV-Cross/tests-other" \
  "${ROOT_DIR}/MobileGlues/MobileGlues-cpp/3rdparty/SPIRV-Cross/reference" \
  "${ROOT_DIR}/MobileGlues/MobileGlues-cpp/3rdparty/SPIRV-Cross"/shaders* \
  "${ROOT_DIR}/MobileGlues/MobileGlues-cpp/3rdparty/glslang/Test" \
  "${ROOT_DIR}/gl4es/tests" \
  "${ROOT_DIR}/gl4es/traces" \
  "${ROOT_DIR}/gl4es/Frameworks" \
  "${ROOT_DIR}/gl4es/media" \
  "${ROOT_DIR}/gl4es/refs"
shopt -u nullglob

# Remove binary artifacts and macOS metadata files inside submodule trees (preserving .git).
SUBMODULES=(
  "MobileGlues"
  "LTW"
  "gl4es"
  "openal-soft"
  "oboe"
  "caciocavallo17"
)

for sub in "${SUBMODULES[@]}"; do
  sub_path="${ROOT_DIR}/${sub}"
  [[ -d "${sub_path}" ]] || continue
  find "${sub_path}" \
    -name .git -prune -o \
    -type f \( \
      -iname '*.spv' -o \
      -iname '*.jar' -o \
      -iname '*.apk' -o \
      -iname '*.so' -o \
      -iname '*.a' -o \
      -iname '*.dll' -o \
      -iname '*.exe' -o \
      -name '.DS_Store' \
    \) -print -exec rm -f {} +
done
