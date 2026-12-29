#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(realpath "$(dirname "$0")")"

# Remove non-source test/reference/media directories from submodule trees.
shopt -s nullglob
rm -rf \
  "${ROOT_DIR}/LTW/ltw/src/main/tinywrapper/glsl_optimizer/src/compiler/glsl/glsl_compiler" \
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
      -iname '*.dylib' -o \
      -name '.DS_Store' \
    \) -print -exec rm -f {} +
done

# Sweep extensionless or misnamed binaries (ELF, static archive, Mach-O, SPIR-V) inside submodules.
python3 - "${ROOT_DIR}" "${SUBMODULES[@]}" <<'PY'
import os, sys

MAGICS = (
    (b'\x7fELF', 'ELF'),
    (b'!<arch>\n', 'AR'),
    (b'\xfe\xed\xfa\xce', 'MachO32'),
    (b'\xce\xfa\xed\xfe', 'MachO32LE'),
    (b'\xfe\xed\xfa\xcf', 'MachO64'),
    (b'\xcf\xfa\xed\xfe', 'MachO64LE'),
    (b'\xca\xfe\xba\xbe', 'MachOFat/Class'),
    (b'\x03\x02\x23\x07', 'SPIRV'),
    (b'\x07\x23\x02\x03', 'SPIRV_BE'),
)

root = sys.argv[1]
for sub in sys.argv[2:]:
    sub_path = os.path.join(root, sub)
    if not os.path.isdir(sub_path):
        continue
    for dp, dns, fns in os.walk(sub_path):
        dns[:] = [d for d in dns if d != '.git']
        for fn in fns:
            p = os.path.join(dp, fn)
            if os.path.islink(p):
                continue
            try:
                with open(p, 'rb') as f:
                    hdr = f.read(8)
            except OSError:
                continue
            for magic, label in MAGICS:
                if hdr.startswith(magic):
                    print(f"Removing {label} binary: {p}")
                    os.remove(p)
                    break
PY
