set(VCPKG_TARGET_ARCHITECTURE x86)
set(VCPKG_CRT_LINKAGE static)
set(VCPKG_LIBRARY_LINKAGE static)

# ASPIA BEGIN: added, the libraries can use SSE2.
set(VCPKG_CXX_FLAGS_RELEASE "${VCPKG_CXX_FLAGS_RELEASE} /arch:SSE2")
set(VCPKG_C_FLAGS_RELEASE "${VCPKG_C_FLAGS_RELEASE} /arch:SSE2")
# ASPIA END

# ASPIA BEGIN: added, turns off the volatile metadata, only the emulator of Windows on ARM uses it.
# clang-cl builds libyuv and does not know this flag.
if(NOT PORT STREQUAL "libyuv")
    set(VCPKG_CXX_FLAGS_RELEASE "${VCPKG_CXX_FLAGS_RELEASE} /volatileMetadata-")
    set(VCPKG_C_FLAGS_RELEASE "${VCPKG_C_FLAGS_RELEASE} /volatileMetadata-")
endif()
# ASPIA END
