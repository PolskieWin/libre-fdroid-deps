cmake_minimum_required(VERSION 3.22.1)
project(spvc_android LANGUAGES CXX)

set(SPIRV_CROSS_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../MobileGlues/MobileGlues-cpp/3rdparty/SPIRV-Cross"
    CACHE PATH "Path to KhronosGroup/SPIRV-Cross source root")

if(NOT EXISTS "${SPIRV_CROSS_DIR}/CMakeLists.txt")
    message(FATAL_ERROR "SPIRV_CROSS_DIR (${SPIRV_CROSS_DIR}) does not contain CMakeLists.txt")
endif()

set(SPIRV_CROSS_SHARED ON CACHE BOOL "" FORCE)
set(SPIRV_CROSS_STATIC OFF CACHE BOOL "" FORCE)
set(SPIRV_CROSS_CLI OFF CACHE BOOL "" FORCE)
set(SPIRV_CROSS_ENABLE_TESTS OFF CACHE BOOL "" FORCE)
set(SPIRV_CROSS_SKIP_INSTALL ON CACHE BOOL "" FORCE)
set(SPIRV_CROSS_EXCEPTIONS_TO_ASSERTIONS OFF CACHE BOOL "" FORCE)
set(SPIRV_CROSS_ENABLE_C_API ON CACHE BOOL "" FORCE)
set(SPIRV_CROSS_ENABLE_GLSL ON CACHE BOOL "" FORCE)
set(SPIRV_CROSS_ENABLE_HLSL ON CACHE BOOL "" FORCE)
set(SPIRV_CROSS_ENABLE_MSL ON CACHE BOOL "" FORCE)
set(SPIRV_CROSS_ENABLE_CPP ON CACHE BOOL "" FORCE)
set(SPIRV_CROSS_ENABLE_REFLECT ON CACHE BOOL "" FORCE)
set(SPIRV_CROSS_ENABLE_UTIL OFF CACHE BOOL "" FORCE)

add_subdirectory("${SPIRV_CROSS_DIR}" "${CMAKE_CURRENT_BINARY_DIR}/spirv-cross")

# Android Bionic requires an unversioned SONAME matching the APK filename.
set_target_properties(spirv-cross-c-shared PROPERTIES
    VERSION ""
    SOVERSION ""
    OUTPUT_NAME "spirv-cross-c-shared"
    LIBRARY_OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
)
target_link_options(spirv-cross-c-shared PRIVATE
    -Wl,-soname,libspirv-cross-c-shared.so
    -Wl,--pack-dyn-relocs=none
)
