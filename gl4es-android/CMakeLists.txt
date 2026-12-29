cmake_minimum_required(VERSION 3.22.1)
project(gl4es_114 LANGUAGES C)

set(GL4ES_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../gl4es" CACHE PATH "Path to PojavLauncherTeam/gl4es source root")

if(NOT EXISTS "${GL4ES_DIR}/include/android_debug.h")
    message(FATAL_ERROR "GL4ES_DIR (${GL4ES_DIR}) does not contain include/android_debug.h")
endif()

# Matches gl4es/Android.mk LOCAL_SRC_FILES
set(GL4ES_SOURCES
    "${GL4ES_DIR}/src/gl/arbconverter.c"
    "${GL4ES_DIR}/src/gl/arbgenerator.c"
    "${GL4ES_DIR}/src/gl/arbhelper.c"
    "${GL4ES_DIR}/src/gl/arbparser.c"
    "${GL4ES_DIR}/src/gl/array.c"
    "${GL4ES_DIR}/src/gl/blend.c"
    "${GL4ES_DIR}/src/gl/blit.c"
    "${GL4ES_DIR}/src/gl/buffers.c"
    "${GL4ES_DIR}/src/gl/build_info.c"
    "${GL4ES_DIR}/src/gl/debug.c"
    "${GL4ES_DIR}/src/gl/decompress.c"
    "${GL4ES_DIR}/src/gl/depth.c"
    "${GL4ES_DIR}/src/gl/directstate.c"
    "${GL4ES_DIR}/src/gl/drawing.c"
    "${GL4ES_DIR}/src/gl/enable.c"
    "${GL4ES_DIR}/src/gl/envvars.c"
    "${GL4ES_DIR}/src/gl/eval.c"
    "${GL4ES_DIR}/src/gl/face.c"
    "${GL4ES_DIR}/src/gl/fog.c"
    "${GL4ES_DIR}/src/gl/fpe.c"
    "${GL4ES_DIR}/src/gl/fpe_cache.c"
    "${GL4ES_DIR}/src/gl/fpe_shader.c"
    "${GL4ES_DIR}/src/gl/framebuffers.c"
    "${GL4ES_DIR}/src/gl/gl_lookup.c"
    "${GL4ES_DIR}/src/gl/getter.c"
    "${GL4ES_DIR}/src/gl/gl4es.c"
    "${GL4ES_DIR}/src/gl/glstate.c"
    "${GL4ES_DIR}/src/gl/hint.c"
    "${GL4ES_DIR}/src/gl/init.c"
    "${GL4ES_DIR}/src/gl/light.c"
    "${GL4ES_DIR}/src/gl/line.c"
    "${GL4ES_DIR}/src/gl/list.c"
    "${GL4ES_DIR}/src/gl/listdraw.c"
    "${GL4ES_DIR}/src/gl/listrl.c"
    "${GL4ES_DIR}/src/gl/loader.c"
    "${GL4ES_DIR}/src/gl/logs.c"
    "${GL4ES_DIR}/src/gl/matrix.c"
    "${GL4ES_DIR}/src/gl/matvec.c"
    "${GL4ES_DIR}/src/gl/oldprogram.c"
    "${GL4ES_DIR}/src/gl/pixel.c"
    "${GL4ES_DIR}/src/gl/planes.c"
    "${GL4ES_DIR}/src/gl/pointsprite.c"
    "${GL4ES_DIR}/src/gl/preproc.c"
    "${GL4ES_DIR}/src/gl/program.c"
    "${GL4ES_DIR}/src/gl/queries.c"
    "${GL4ES_DIR}/src/gl/raster.c"
    "${GL4ES_DIR}/src/gl/render.c"
    "${GL4ES_DIR}/src/gl/samplers.c"
    "${GL4ES_DIR}/src/gl/shader.c"
    "${GL4ES_DIR}/src/gl/shaderconv.c"
    "${GL4ES_DIR}/src/gl/shader_hacks.c"
    "${GL4ES_DIR}/src/gl/stack.c"
    "${GL4ES_DIR}/src/gl/stencil.c"
    "${GL4ES_DIR}/src/gl/string_utils.c"
    "${GL4ES_DIR}/src/gl/stubs.c"
    "${GL4ES_DIR}/src/gl/texenv.c"
    "${GL4ES_DIR}/src/gl/texgen.c"
    "${GL4ES_DIR}/src/gl/texture.c"
    "${GL4ES_DIR}/src/gl/texture_compressed.c"
    "${GL4ES_DIR}/src/gl/texture_params.c"
    "${GL4ES_DIR}/src/gl/texture_read.c"
    "${GL4ES_DIR}/src/gl/texture_3d.c"
    "${GL4ES_DIR}/src/gl/uniform.c"
    "${GL4ES_DIR}/src/gl/vertexattrib.c"
    "${GL4ES_DIR}/src/gl/wrap/gl4eswraps.c"
    "${GL4ES_DIR}/src/gl/wrap/gles.c"
    "${GL4ES_DIR}/src/gl/wrap/glstub.c"
    "${GL4ES_DIR}/src/gl/math/matheval.c"
    "${GL4ES_DIR}/src/glx/hardext.c"
    "${GL4ES_DIR}/src/glx/glx.c"
    "${GL4ES_DIR}/src/glx/lookup.c"
    "${GL4ES_DIR}/src/glx/gbm.c"
    "${GL4ES_DIR}/src/glx/streaming.c"
)

add_library(gl4es_114 SHARED ${GL4ES_SOURCES})

set_target_properties(gl4es_114 PROPERTIES OUTPUT_NAME "gl4es_114")

target_include_directories(gl4es_114 PRIVATE "${GL4ES_DIR}/include")

target_compile_options(gl4es_114 PRIVATE
    -std=gnu99
    -O3
    -funwind-tables
    -fvisibility=hidden
    "SHELL:-include \"${GL4ES_DIR}/include/android_debug.h\""
    -DNOX11
    -DNO_GBM
    -DDEFAULT_ES=2
    -Wno-typedef-redefinition
    -Wno-dangling-else
)

target_link_options(gl4es_114 PRIVATE -Wl,-soname,libgl4es_114.so)

target_link_libraries(gl4es_114 PRIVATE log m dl)
