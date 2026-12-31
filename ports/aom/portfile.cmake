vcpkg_from_git(
    OUT_SOURCE_PATH SOURCE_PATH
    URL "https://aomedia.googlesource.com/aom"
    # ASPIA BEGIN: was the release 3.15.3 (b141d9c45db236335351c8a4b2a14b3ade27c937) with FETCH_REF.
    # This is the last commit of main on 2026-12-31. It encodes screen content more quickly, and no
    # release has these changes.
    REF 1ac0eace3fe5dfe4ce32421573ac4c4cc528306c
    # ASPIA END
    HEAD_REF main
    PATCHES
        aom-rename-static.diff
        # ASPIA BEGIN: added, these changes are in review. Remove a patch when main has its change.
        aspia_rtc_frame_motion.patch # https://aomedia-review.googlesource.com/c/aom/+/225541
        aspia_rtc_moved_blocks.patch # https://aomedia-review.googlesource.com/c/aom/+/225542
        aspia_rtc_ref_frame_costs.patch # https://aomedia-review.googlesource.com/c/aom/+/226061
        aspia_rtc_lookahead_copy.patch # https://aomedia-review.googlesource.com/c/aom/+/225521
        aspia_rtc_mode_cost_update.patch # https://aomedia-review.googlesource.com/c/aom/+/227141
        aspia_palette_simd.patch # https://aomedia-review.googlesource.com/c/aom/+/227342
        aspia_rtc_exact_uv_intra.patch # https://aomedia-review.googlesource.com/c/aom/+/227341
        aspia_tile_pack_params.patch # https://aomedia-review.googlesource.com/c/aom/+/227361
        aspia_tx_mode_cdef_pick.patch # https://aomedia-review.googlesource.com/c/aom/+/227362
        aspia_rtc_pack_tiles_early.patch # https://aomedia-review.googlesource.com/c/aom/+/227363
        aspia_rtc_highbd_block_yrd.patch # https://aomedia-review.googlesource.com/c/aom/+/221902
        # These changes are ours. They add SIMD code, and they do not change the encoded video.
        aspia_cdf_update_simd.patch
        aspia_vector_match_simd.patch
        aspia_vector_sad_below_avx2.patch
        aspia_palette_indices_avx2.patch
        aspia_txb_abs_sum_simd.patch
        # ASPIA END
)

vcpkg_find_acquire_program(PERL)

if(VCPKG_TARGET_ARCHITECTURE MATCHES "^(x86|x64)$")
    # Upstream AOM only uses NASM on x86-family targets. Non-x86 targets such as
    # Apple Silicon configure with ENABLE_NASM=OFF and should not require nasm.
    vcpkg_find_acquire_program(NASM)
    set(aom_nasm_compiler "-DCMAKE_ASM_NASM_COMPILER=${NASM}")
endif()

set(aom_target_cpu "")
# ASPIA: was MATCHES "^arm", clang-cl builds the NEON code for ARM64.
if(VCPKG_TARGET_IS_UWP OR (VCPKG_TARGET_IS_WINDOWS AND VCPKG_TARGET_ARCHITECTURE STREQUAL "arm"))
    # UWP + aom's assembler files result in weirdness and build failures
    # Also, disable assembly on ARM and ARM64 Windows to fix compilation issues.
    set(aom_target_cpu "-DAOM_TARGET_CPU=generic")
endif()

if(VCPKG_TARGET_ARCHITECTURE STREQUAL "arm" AND VCPKG_TARGET_IS_LINUX)
    set(aom_target_cpu "-DENABLE_NEON=OFF")
endif()

# ASPIA BEGIN: added, clang-cl builds the library on Windows. The encoder is faster than with MSVC.
vcpkg_cmake_get_vars(cmake_vars_file)
include("${cmake_vars_file}")
if(VCPKG_DETECTED_CMAKE_C_COMPILER_ID STREQUAL "MSVC" AND NOT VCPKG_TARGET_IS_UWP)
    vcpkg_find_acquire_program(CLANG)
    get_filename_component(CLANG "${CLANG}" DIRECTORY)

    if(VCPKG_TARGET_ARCHITECTURE STREQUAL "arm")
        set(CLANG_TARGET "arm")
    elseif(VCPKG_TARGET_ARCHITECTURE STREQUAL "arm64")
        set(CLANG_TARGET "aarch64")
    elseif(VCPKG_TARGET_ARCHITECTURE STREQUAL "x86")
        set(CLANG_TARGET "i686")
    elseif(VCPKG_TARGET_ARCHITECTURE STREQUAL "x64")
        set(CLANG_TARGET "x86_64")
    else()
        message(FATAL_ERROR "Unsupported target architecture")
    endif()

    string(APPEND VCPKG_DETECTED_CMAKE_CXX_FLAGS " --target=${CLANG_TARGET}-pc-windows-msvc")
    string(APPEND VCPKG_DETECTED_CMAKE_C_FLAGS " --target=${CLANG_TARGET}-pc-windows-msvc")

    # clang-cl does not know this flag of the triplets.
    string(REPLACE "/volatileMetadata-" "" VCPKG_CXX_FLAGS_RELEASE "${VCPKG_CXX_FLAGS_RELEASE}")
    string(REPLACE "/volatileMetadata-" "" VCPKG_C_FLAGS_RELEASE "${VCPKG_C_FLAGS_RELEASE}")

    set(aom_clang_options
        "-DCMAKE_CXX_COMPILER=${CLANG}/clang-cl.exe"
        "-DCMAKE_C_COMPILER=${CLANG}/clang-cl.exe"
        "-DCMAKE_CXX_FLAGS=${VCPKG_DETECTED_CMAKE_CXX_FLAGS}"
        "-DCMAKE_C_FLAGS=${VCPKG_DETECTED_CMAKE_C_FLAGS}"
    )
endif()
# ASPIA END

# ASPIA BEGIN: added, the NDK does not have the default assembler of aom ("as").
if(VCPKG_TARGET_IS_ANDROID AND VCPKG_TARGET_ARCHITECTURE MATCHES "^arm")
    set(aom_asm_compiler "-DCMAKE_ASM_COMPILER=${VCPKG_DETECTED_CMAKE_C_COMPILER}")
endif()
# ASPIA END

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
        ${aom_target_cpu}
        ${aom_clang_options} # ASPIA: added, the options of clang-cl.
        ${aom_asm_compiler} # ASPIA: added, the assembler for Android.
        -DENABLE_APPS=OFF
        -DENABLE_DOCS=OFF
        -DENABLE_EXAMPLES=OFF
        -DENABLE_TESTDATA=OFF
        -DENABLE_TESTS=OFF
        -DENABLE_TOOLS=OFF
        -DTHREADS_PREFER_PTHREAD_FLAG=ON
        # ASPIA BEGIN: added, only the encoder for real time and 8-bit video is necessary. dav1d is
        # the decoder.
        -DCONFIG_REALTIME_ONLY=1
        -DCONFIG_AV1_DECODER=0
        -DCONFIG_AV1_HIGHBITDEPTH=0
        -DCONFIG_DENOISE=0
        -DCONFIG_QUANT_MATRIX=0
        # ASPIA END
        ${aom_nasm_compiler}
        "-DPERL_EXECUTABLE=${PERL}"
)

vcpkg_cmake_install()
vcpkg_cmake_config_fixup(CONFIG_PATH lib/cmake/AOM)
vcpkg_copy_pdbs()
vcpkg_fixup_pkgconfig()

file(REMOVE_RECURSE
    "${CURRENT_PACKAGES_DIR}/debug/include"
    "${CURRENT_PACKAGES_DIR}/debug/share"
)

vcpkg_install_copyright(FILE_LIST
    "${SOURCE_PATH}/LICENSE"
    "${SOURCE_PATH}/PATENTS"
    "${SOURCE_PATH}/third_party/fastfeat/LICENSE"
    # ASPIA: third_party/vector/LICENSE is removed, this commit does not have the file.
    "${SOURCE_PATH}/third_party/x86inc/LICENSE"
)
