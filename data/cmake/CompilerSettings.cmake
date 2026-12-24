# Compiler settings that are shared by all targets, and options that affect the
# whole renderer. The latter are explained in doc/compiling.tex

include(CheckCXXCompilerFlag)
include(CheckCXXSourceCompiles)
include(CMakeDependentOption)

# The architecture may have changed since the last run (CMAKE_OSX_ARCHITECTURES)
unset(MTS_X86 CACHE)
check_cxx_source_compiles("
  #if !defined(__x86_64__) && !defined(__i386__) && !defined(_M_X64) && !defined(_M_IX86)
  #error Not an x86 processor
  #endif
  int main() { return 0; }" MTS_X86)

# ===== Options =====

option(MTS_DEBUG "Enable assertions etc. (also in release builds)" ON)
option(MTS_KD_DEBUG "Enable additional checks in the kd-tree" OFF)
option(MTS_KD_CONSERVE_MEMORY "Use a compact but slower representation for triangles" OFF)
option(DOUBLE_PRECISION "Do all computation in double precision" OFF)
option(MTS_GUI_SOFTWARE_FALLBACK "Don't use OpenGL for the realtime preview of the GUI" OFF)
cmake_dependent_option(MTS_SSE "Enable optimized SSE routines" ON
  "MTS_X86;NOT DOUBLE_PRECISION" OFF)
cmake_dependent_option(MTS_HAS_COHERENT_RT "Enable coherent ray tracing" ON
  "MTS_SSE;NOT MTS_KD_CONSERVE_MEMORY" OFF)
cmake_dependent_option(MTS_DEBUG_FP "Raise floating point exceptions for NaNs and overflows" OFF
  "NOT DOUBLE_PRECISION" OFF)
set(SPECTRUM_SAMPLES 3 CACHE STRING "Number of spectral samples (3: RGB rendering)")

set(MTS_DEFINITIONS SPECTRUM_SAMPLES=${SPECTRUM_SAMPLES})
if(DOUBLE_PRECISION)
  list(APPEND MTS_DEFINITIONS DOUBLE_PRECISION)
else()
  list(APPEND MTS_DEFINITIONS SINGLE_PRECISION)
endif()
foreach(name MTS_DEBUG MTS_KD_DEBUG MTS_KD_CONSERVE_MEMORY MTS_SSE MTS_HAS_COHERENT_RT
    MTS_DEBUG_FP MTS_GUI_SOFTWARE_FALLBACK)
  if(${name})
    list(APPEND MTS_DEFINITIONS ${name})
  endif()
endforeach()

# ===== Compiler flags =====

# C++17 removed several features that Mitsuba relies on
set(CMAKE_CXX_STANDARD 14 CACHE STRING "Version of the C++ standard")
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_C_VISIBILITY_PRESET hidden)
set(CMAKE_CXX_VISIBILITY_PRESET hidden)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

if(MSVC)
  # The precompiled dependencies are linked against the release version of the runtime library.
  # It doesn't support the run-time checks that CMake would otherwise activate in debug builds
  set(CMAKE_MSVC_RUNTIME_LIBRARY MultiThreadedDLL)
  set(CMAKE_MSVC_RUNTIME_CHECKS "")
  string(REPLACE "/RTC1" "" CMAKE_C_FLAGS_DEBUG "${CMAKE_C_FLAGS_DEBUG}")
  string(REPLACE "/RTC1" "" CMAKE_CXX_FLAGS_DEBUG "${CMAKE_CXX_FLAGS_DEBUG}")
  add_link_options(/NODEFAULTLIB:LIBCMT)
  # Visual Studio 2017 miscompiles Mitsuba when using /Ob2
  string(REPLACE "/Ob2" "/Ob1" CMAKE_CXX_FLAGS_RELEASE "${CMAKE_CXX_FLAGS_RELEASE}")
  set(CMAKE_INTERPROCEDURAL_OPTIMIZATION_RELEASE ON)
  add_compile_options("$<$<COMPILE_LANGUAGE:C,CXX>:/W3;/fp:fast;/GS->")
  add_compile_definitions(WIN32)
  if(CMAKE_SIZEOF_VOID_P EQUAL 8)
    add_compile_definitions(WIN64)
  endif()
else()
  # All builds include debug symbols and assertions (unlike in CMake's default release configuration)
  add_compile_options(-Wall -g -UNDEBUG -funsafe-math-optimizations -fno-math-errno)

  # Error messages should refer to source files using relative paths
  check_cxx_compiler_flag(-fmacro-prefix-map=a=b MTS_HAS_MACRO_PREFIX_MAP)
  if(MTS_HAS_MACRO_PREFIX_MAP)
    add_compile_options(-fmacro-prefix-map=${PROJECT_SOURCE_DIR}/=)
  endif()

  if(MTS_X86)
    # By default, Linux builds run on any 64 bit processor. Those for macOS target the current machine
    if(APPLE AND CMAKE_HOST_SYSTEM_PROCESSOR STREQUAL "x86_64")
      set(march native)
    else()
      set(march nocona)
    endif()
    set(MTS_MARCH ${march} CACHE STRING "Instruction set, i.e. the argument of the -march compiler flag")
    add_compile_options(-march=${MTS_MARCH})
  endif()

  if(APPLE)
    enable_language(OBJCXX)
    set(CMAKE_OBJCXX_VISIBILITY_PRESET hidden)
    add_compile_options(-Wno-deprecated-declarations
      $<$<COMPILE_LANGUAGE:OBJCXX>:-fno-strict-aliasing>)
  else()
    # GCC generates different code when this is specified explicitly, i.e. even at -O3
    add_compile_options(-ftree-vectorize)
    if(MTS_X86)
      add_compile_options(-msse2 -mfpmath=sse)
      if(CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
        # Faster access to thread-local storage
        add_compile_options(-mtls-dialect=gnu2)
      endif()
    endif()
  endif()
endif()
