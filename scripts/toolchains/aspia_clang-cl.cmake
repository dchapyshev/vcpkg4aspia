# ASPIA: this file is ours, the triplets x64-windows-static and arm64-windows-static use it to compile the ports
# with clang-cl.

# This is the clang-cl of Visual Studio. The project also uses this compiler.
if("$ENV{VSCMD_ARG_HOST_ARCH}" STREQUAL "arm64")
    set(ASPIA_LLVM_DIR "ARM64")
else()
    set(ASPIA_LLVM_DIR "x64")
endif()
file(TO_CMAKE_PATH "$ENV{VCINSTALLDIR}/Tools/Llvm/${ASPIA_LLVM_DIR}/bin/clang-cl.exe" ASPIA_CLANG_CL)
if(NOT EXISTS "${ASPIA_CLANG_CL}")
    message(FATAL_ERROR "clang-cl is not found. Install the \"C++ Clang Compiler for Windows\" component of Visual Studio.")
endif()

set(CMAKE_C_COMPILER "${ASPIA_CLANG_CL}" CACHE FILEPATH "")
set(CMAKE_CXX_COMPILER "${ASPIA_CLANG_CL}" CACHE FILEPATH "")

if(VCPKG_TARGET_ARCHITECTURE STREQUAL "arm64")
    # The x64 version of clang-cl makes x64 code if there is no target.
    set(CMAKE_C_COMPILER_TARGET "aarch64-pc-windows-msvc" CACHE STRING "")
    set(CMAKE_CXX_COMPILER_TARGET "aarch64-pc-windows-msvc" CACHE STRING "")
endif()

# windows.cmake sets /c65001 here. CMake uses clang-cl as the preprocessor of the resource files, and clang-cl
# does not know this flag.
set(CMAKE_RC_FLAGS "/DWIN32" CACHE STRING "")

include("${CMAKE_CURRENT_LIST_DIR}/windows.cmake")
