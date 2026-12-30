set(VCPKG_TARGET_ARCHITECTURE x64)
set(VCPKG_CRT_LINKAGE static)
set(VCPKG_LIBRARY_LINKAGE static)
set(VCPKG_PROVIDED_FORTRAN ON)

# ASPIA BEGIN: added, turns off the volatile metadata, only the emulator of Windows on ARM uses it.
# clang-cl builds libyuv and does not know this flag.
if(NOT PORT STREQUAL "libyuv")
    set(VCPKG_CXX_FLAGS_RELEASE "${VCPKG_CXX_FLAGS_RELEASE} /volatileMetadata-")
    set(VCPKG_C_FLAGS_RELEASE "${VCPKG_C_FLAGS_RELEASE} /volatileMetadata-")
endif()
# ASPIA END
