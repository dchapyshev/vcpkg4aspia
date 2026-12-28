vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO videolan/dav1d
    REF "${VERSION}"
    # ASPIA: this hash is for version 1.6.0. It was for version 1.5.5.
    SHA512 bde9a178955a5f7dac61af560ebd74eb838ae53821e7f6d4baaca76ea467db89e5306871aebfb092d90003593dcfe89dc0de5fe4742918fa15b04d9b27b16034
    HEAD_REF master
)

if (VCPKG_TARGET_ARCHITECTURE STREQUAL "x86" OR VCPKG_TARGET_ARCHITECTURE STREQUAL "x64")
    vcpkg_find_acquire_program(NASM)
    get_filename_component(NASM_EXE_PATH ${NASM} DIRECTORY)
    vcpkg_add_to_path(${NASM_EXE_PATH})
elseif (VCPKG_TARGET_IS_WINDOWS)
    vcpkg_find_acquire_program(GASPREPROCESSOR)
    foreach(GAS_PATH ${GASPREPROCESSOR})
        get_filename_component(GAS_ITEM_PATH ${GAS_PATH} DIRECTORY)
        vcpkg_add_to_path(${GAS_ITEM_PATH})
    endforeach(GAS_PATH)
endif()

set(LIBRARY_TYPE ${VCPKG_LIBRARY_LINKAGE})
if (LIBRARY_TYPE STREQUAL "dynamic")
    set(LIBRARY_TYPE "shared")
endif(LIBRARY_TYPE STREQUAL "dynamic")

# ASPIA BEGIN: added, Meson does not accept a Windows path as the prefix for Android. The prefix is
# the name of the package directory, and DESTDIR is its parent directory.
if(VCPKG_HOST_IS_WINDOWS AND VCPKG_TARGET_IS_ANDROID)
    cmake_path(GET CURRENT_PACKAGES_DIR FILENAME package_name)
    cmake_path(GET CURRENT_PACKAGES_DIR PARENT_PATH packages_root)
    set(CURRENT_PACKAGES_DIR "/${package_name}")
endif()
# ASPIA END

vcpkg_configure_meson(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
        --default-library=${LIBRARY_TYPE}
        -Denable_tests=false
        -Denable_tools=false
)

# ASPIA BEGIN: was only vcpkg_install_meson(), it clears DESTDIR.
if(VCPKG_HOST_IS_WINDOWS AND VCPKG_TARGET_IS_ANDROID)
    set(CURRENT_PACKAGES_DIR "${packages_root}/${package_name}")
    set(ENV{DESTDIR} "${packages_root}")
    vcpkg_find_acquire_program(NINJA)
    foreach(build_type IN ITEMS dbg rel)
        vcpkg_execute_required_process(
            COMMAND "${NINJA}" install -v
            WORKING_DIRECTORY "${CURRENT_BUILDTREES_DIR}/${TARGET_TRIPLET}-${build_type}"
            LOGNAME package-${TARGET_TRIPLET}-${build_type}
        )
    endforeach()
    unset(ENV{DESTDIR})
else()
    vcpkg_install_meson()
endif()
# ASPIA END

vcpkg_copy_pdbs()
vcpkg_fixup_pkgconfig()

file(INSTALL "${CMAKE_CURRENT_LIST_DIR}/usage" DESTINATION "${CURRENT_PACKAGES_DIR}/share/${PORT}")
vcpkg_install_copyright(
    FILE_LIST
        "${SOURCE_PATH}/COPYING"
        "${SOURCE_PATH}/src/ext/x86/x86inc.asm"
)
