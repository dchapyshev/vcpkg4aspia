set(VCPKG_TARGET_ARCHITECTURE x64)
set(VCPKG_CRT_LINKAGE static)
set(VCPKG_LIBRARY_LINKAGE static)
set(VCPKG_PROVIDED_FORTRAN ON)

# ASPIA BEGIN: added, clang-cl compiles these libraries. MSVC compiles the other ports.
set(ASPIA_CLANG_CL_PORTS
    abseil aom asio bzip2 curl dav1d double-conversion freetype gtest harfbuzz libjpeg-turbo libpng libwebm
    libyuv md4c miniupnpc nayuki-qr-code-generator openssl opus pcre2 protobuf qtbase qtsvg qttools sqlite3
    utf8-range zlib zstd)

if(PORT IN_LIST ASPIA_CLANG_CL_PORTS)
    set(VCPKG_CHAINLOAD_TOOLCHAIN_FILE "${CMAKE_CURRENT_LIST_DIR}/../scripts/toolchains/aspia_clang-cl.cmake")
    # Without this variable, vcpkg does not load the environment of Visual Studio for a different toolchain.
    set(VCPKG_LOAD_VCVARS_ENV ON)
endif()

if(PORT MATCHES "^(qtbase|qtsvg|qttools)$")
    # Qt sets this flag only for MSVC. With this flag, the linker can remove the data that the applications
    # do not use.
    set(VCPKG_CXX_FLAGS_RELEASE "${VCPKG_CXX_FLAGS_RELEASE} /Gw")
    set(VCPKG_C_FLAGS_RELEASE "${VCPKG_C_FLAGS_RELEASE} /Gw")
endif()

if(PORT STREQUAL "qtbase")
    # Qt enables this feature only for clang. It writes a pattern to each local variable.
    set(VCPKG_CMAKE_CONFIGURE_OPTIONS "-DFEATURE_trivial_auto_var_init_pattern:BOOL=OFF")
endif()
# ASPIA END

# ASPIA BEGIN: added, turns off the volatile metadata, only the emulator of Windows on ARM uses it.
# clang-cl does not know this flag.
if(NOT PORT IN_LIST ASPIA_CLANG_CL_PORTS)
    set(VCPKG_CXX_FLAGS_RELEASE "${VCPKG_CXX_FLAGS_RELEASE} /volatileMetadata-")
    set(VCPKG_C_FLAGS_RELEASE "${VCPKG_C_FLAGS_RELEASE} /volatileMetadata-")
endif()
# ASPIA END
