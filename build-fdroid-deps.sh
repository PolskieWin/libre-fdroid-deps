#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(realpath "$(dirname "$0")")"
CACIO17_COMMIT="ff22b6c2a88f2a777a14eeb804bd30dd150a66d6-jdk25"

NDK_DIR=""
ABI=""
OUT_JNI=""
OUT_CACIO=""
BUILD_DIR=""
ONLY="mobileglues,ltw,gl4es,openal,spvc,cacio17"

usage() {
  echo "Usage: $0 --ndk <path> --abi <abi> --out-jni <dir> --out-cacio <dir> --build-dir <dir> [--only <targets>]" >&2
  echo "Targets: mobileglues,ltw,gl4es,openal,spvc,cacio17" >&2
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ndk)       NDK_DIR="$2"; shift 2 ;;
    --abi)       ABI="$2"; shift 2 ;;
    --out-jni)   OUT_JNI="$2"; shift 2 ;;
    --out-cacio) OUT_CACIO="$2"; shift 2 ;;
    --build-dir) BUILD_DIR="$2"; shift 2 ;;
    --only)      ONLY="$2"; shift 2 ;;
    -h|--help)   usage ;;
    *) echo "Unknown argument: $1" >&2; usage ;;
  esac
done

[[ -n "${BUILD_DIR}" ]] || { echo "Error: --build-dir is required" >&2; usage; }

want_target() {
  case ",${ONLY}," in
    *",$1,"*) return 0 ;;
    *) return 1 ;;
  esac
}

# Validate target names
IFS=',' read -r -a TARGET_LIST <<< "${ONLY}"
NEED_NATIVE=0
NEED_CACIO=0
for t in "${TARGET_LIST[@]}"; do
  case "${t}" in
    mobileglues|ltw|gl4es|openal|spvc) NEED_NATIVE=1 ;;
    cacio17) NEED_CACIO=1 ;;
    *) echo "Error: unknown target '${t}'" >&2; usage ;;
  esac
done

mkdir -p "${BUILD_DIR}"
BUILD_DIR="$(realpath "${BUILD_DIR}")"

if [[ "${NEED_NATIVE}" -eq 1 ]]; then
  [[ -n "${NDK_DIR}" ]] || { echo "Error: --ndk is required for native targets" >&2; usage; }
  [[ -n "${ABI}" ]] || { echo "Error: --abi is required for native targets" >&2; usage; }
  [[ -n "${OUT_JNI}" ]] || { echo "Error: --out-jni is required for native targets" >&2; usage; }
  NDK_DIR="$(realpath "${NDK_DIR}")"
  TOOLCHAIN="${NDK_DIR}/build/cmake/android.toolchain.cmake"
  [[ -f "${TOOLCHAIN}" ]] || { echo "Error: NDK toolchain not found at ${TOOLCHAIN}" >&2; exit 1; }
  mkdir -p "${OUT_JNI}"
  OUT_JNI="$(realpath "${OUT_JNI}")"
fi

if [[ "${NEED_CACIO}" -eq 1 ]]; then
  [[ -n "${OUT_CACIO}" ]] || { echo "Error: --out-cacio is required for cacio17" >&2; usage; }
  mkdir -p "${OUT_CACIO}"
  OUT_CACIO="$(realpath "${OUT_CACIO}")"
fi

JOBS="$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)"

if want_target mobileglues; then
  echo "==> Building libmobileglues.so (${ABI})"
  MG_BUILD="${BUILD_DIR}/mobileglues-${ABI}"
  cmake -G Ninja \
    -S "${ROOT_DIR}/MobileGlues/MobileGlues-cpp" \
    -B "${MG_BUILD}" \
    -DCMAKE_TOOLCHAIN_FILE="${TOOLCHAIN}" \
    -DANDROID_ABI="${ABI}" \
    -DANDROID_PLATFORM=android-23 \
    -DANDROID_STL=c++_static \
    -DCMAKE_BUILD_TYPE=Release
  cmake --build "${MG_BUILD}" --target mobileglues -j "${JOBS}"
  cp -f "${MG_BUILD}/libmobileglues.so" "${OUT_JNI}/libmobileglues.so"
fi

if want_target ltw; then
  echo "==> Building libltw.so (${ABI})"
  LTW_BUILD="${BUILD_DIR}/ltw-${ABI}"
  cmake -G Ninja \
    -S "${ROOT_DIR}/LTW/ltw/src/main/tinywrapper" \
    -B "${LTW_BUILD}" \
    -DCMAKE_TOOLCHAIN_FILE="${TOOLCHAIN}" \
    -DANDROID_ABI="${ABI}" \
    -DANDROID_PLATFORM=android-23 \
    -DANDROID_STL=c++_static \
    -DCMAKE_BUILD_TYPE=Release
  cmake --build "${LTW_BUILD}" --target ltw -j "${JOBS}"
  cp -f "${LTW_BUILD}/libltw.so" "${OUT_JNI}/libltw.so"
fi

if want_target gl4es; then
  echo "==> Building libgl4es_114.so (${ABI})"
  GL4ES_BUILD="${BUILD_DIR}/gl4es-${ABI}"
  cmake -G Ninja \
    -S "${ROOT_DIR}/gl4es-android" \
    -B "${GL4ES_BUILD}" \
    -DCMAKE_TOOLCHAIN_FILE="${TOOLCHAIN}" \
    -DANDROID_ABI="${ABI}" \
    -DANDROID_PLATFORM=android-23 \
    -DANDROID_STL=c++_static \
    -DCMAKE_BUILD_TYPE=Release \
    -DGL4ES_DIR="${ROOT_DIR}/gl4es"
  cmake --build "${GL4ES_BUILD}" --target gl4es_114 -j "${JOBS}"
  cp -f "${GL4ES_BUILD}/libgl4es_114.so" "${OUT_JNI}/libgl4es_114.so"
fi

if want_target openal; then
  echo "==> Building libopenal.so (${ABI})"
  OAL_BUILD="${BUILD_DIR}/openal-${ABI}"
  cmake -G Ninja \
    -S "${ROOT_DIR}/openal-soft" \
    -B "${OAL_BUILD}" \
    -DCMAKE_TOOLCHAIN_FILE="${TOOLCHAIN}" \
    -DANDROID_ABI="${ABI}" \
    -DANDROID_PLATFORM=android-23 \
    -DANDROID_STL=c++_static \
    -DCMAKE_C_FLAGS=-O3 \
    -DCMAKE_SHARED_LINKER_FLAGS=-Wl,--pack-dyn-relocs=none \
    -DCMAKE_BUILD_TYPE=Release \
    -DALSOFT_BACKEND_PIPEWIRE=OFF \
    -DALSOFT_BACKEND_PULSEAUDIO=OFF \
    -DALSOFT_BACKEND_ALSA=OFF \
    -DALSOFT_BACKEND_OSS=OFF \
    -DALSOFT_BACKEND_SOLARIS=OFF \
    -DALSOFT_BACKEND_SNDIO=OFF \
    -DALSOFT_BACKEND_JACK=OFF \
    -DALSOFT_BACKEND_OBOE=ON \
    -DALSOFT_BACKEND_OPENSL=ON \
    -DALSOFT_BACKEND_SDL2=OFF \
    -DALSOFT_BACKEND_SDL3=OFF \
    -DALSOFT_BACKEND_WAVE=OFF \
    -DALSOFT_REQUIRE_OBOE=ON \
    -DALSOFT_REQUIRE_OPENSL=ON \
    -DALSOFT_UTILS=OFF \
    -DALSOFT_EXAMPLES=OFF \
    -DOBOE_SOURCE="${ROOT_DIR}/oboe"
  cmake --build "${OAL_BUILD}" --target OpenAL -j "${JOBS}"
  cp -f "${OAL_BUILD}/libopenal.so" "${OUT_JNI}/libopenal.so"
fi

if want_target spvc; then
  echo "==> Building libspirv-cross-c-shared.so (${ABI})"
  SPVC_BUILD="${BUILD_DIR}/spvc-${ABI}"
  cmake -G Ninja \
    -S "${ROOT_DIR}/spvc-android" \
    -B "${SPVC_BUILD}" \
    -DCMAKE_TOOLCHAIN_FILE="${TOOLCHAIN}" \
    -DANDROID_ABI="${ABI}" \
    -DANDROID_PLATFORM=android-23 \
    -DANDROID_STL=c++_static \
    -DCMAKE_CXX_FLAGS=-O3 \
    -DCMAKE_BUILD_TYPE=Release \
    -DSPIRV_CROSS_DIR="${ROOT_DIR}/MobileGlues/MobileGlues-cpp/3rdparty/SPIRV-Cross"
  cmake --build "${SPVC_BUILD}" --target spirv-cross-c-shared -j "${JOBS}"
  cp -f "${SPVC_BUILD}/libspirv-cross-c-shared.so" "${OUT_JNI}/libspirv-cross-c-shared.so"
fi

if want_target cacio17; then
  echo "==> Building cacio-tta.jar (offline JDK 17)"
  CACIO_WORK="${BUILD_DIR}/cacio17"
  CACIO_SRC="${CACIO_WORK}/src"
  CLASSES_DIR="${CACIO_WORK}/classes"
  SOURCES_LIST="${CACIO_WORK}/sources.txt"
  MANIFEST_FILE="${CACIO_WORK}/MANIFEST.MF"

  rm -rf "${CACIO_WORK}"
  mkdir -p "${CACIO_SRC}" "${CLASSES_DIR}"

  cp -r "${ROOT_DIR}/caciocavallo17/cacio-shared/src/main/java/." "${CACIO_SRC}/"
  cp -r "${ROOT_DIR}/caciocavallo17/cacio-tta/src/main/java/." "${CACIO_SRC}/"
  python3 "${ROOT_DIR}/patch-cacio17-jdk25.py" "${CACIO_SRC}"

  find "${CACIO_SRC}" -type f -name '*.java' | sort > "${SOURCES_LIST}"

  javac \
    -source 17 \
    -target 17 \
    -encoding UTF-8 \
    -XDignore.symbol.file=true \
    --add-exports=java.desktop/java.awt.peer=ALL-UNNAMED \
    --add-exports=java.desktop/sun.awt=ALL-UNNAMED \
    --add-exports=java.desktop/sun.awt.event=ALL-UNNAMED \
    --add-exports=java.desktop/sun.font=ALL-UNNAMED \
    --add-exports=java.desktop/sun.java2d=ALL-UNNAMED \
    --add-exports=java.desktop/sun.java2d.pipe=ALL-UNNAMED \
    --add-exports=java.desktop/sun.awt.image=ALL-UNNAMED \
    --add-exports=java.desktop/java.awt.dnd.peer=ALL-UNNAMED \
    --add-exports=java.desktop/sun.awt.datatransfer=ALL-UNNAMED \
    -d "${CLASSES_DIR}" \
    "@${SOURCES_LIST}"

  for res_dir in \
    "${ROOT_DIR}/caciocavallo17/cacio-shared/src/main/resources" \
    "${ROOT_DIR}/caciocavallo17/cacio-tta/src/main/resources"; do
    if [[ -d "${res_dir}" ]]; then
      cp -r "${res_dir}/." "${CLASSES_DIR}/"
    fi
  done

  printf 'Manifest-Version: 1.0\nPremain-Class: com.github.caciocavallosilano.cacio.ctc.CTCPreloadAgent\n' > "${MANIFEST_FILE}"
  jar cfm "${OUT_CACIO}/cacio-tta.jar" "${MANIFEST_FILE}" -C "${CLASSES_DIR}" .
  printf '%s\n' "${CACIO17_COMMIT}" > "${OUT_CACIO}/version"
fi

echo "==> Done (targets: ${ONLY})"
