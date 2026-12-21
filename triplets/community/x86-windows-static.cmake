set(VCPKG_TARGET_ARCHITECTURE x86)
set(VCPKG_CRT_LINKAGE static)
set(VCPKG_LIBRARY_LINKAGE static)
set(VCPKG_CXX_FLAGS_RELEASE "${VCPKG_CXX_FLAGS_RELEASE} /arch:SSE2")
set(VCPKG_C_FLAGS_RELEASE "${VCPKG_C_FLAGS_RELEASE} /arch:SSE2")

# clang-cl builds libyuv and does not know this flag.
if(NOT PORT STREQUAL "libyuv")
    set(VCPKG_CXX_FLAGS_RELEASE "${VCPKG_CXX_FLAGS_RELEASE} /volatileMetadata-")
    set(VCPKG_C_FLAGS_RELEASE "${VCPKG_C_FLAGS_RELEASE} /volatileMetadata-")
endif()
