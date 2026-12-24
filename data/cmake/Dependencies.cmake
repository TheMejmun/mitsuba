# Locates the libraries that are used by Mitsuba

include(CheckCXXSourceCompiles)
include(FeatureSummary)

# Don't pick up libraries that happen to be part of an unrelated framework
set(CMAKE_FIND_FRAMEWORK LAST)

# ===== Precompiled dependencies for macOS and Windows =====

if(APPLE OR WIN32)
  set(MTS_DEPENDENCIES_DIR ${PROJECT_SOURCE_DIR}/dependencies)
  if(NOT IS_DIRECTORY ${MTS_DEPENDENCIES_DIR})
    message(FATAL_ERROR "The required build dependency files are missing. Please see doc/compiling.tex "
      "for details on how to get them.")
  endif()

  set(version unknown)
  foreach(name version version.txt)
    if(EXISTS ${MTS_DEPENDENCIES_DIR}/${name})
      file(STRINGS ${MTS_DEPENDENCIES_DIR}/${name} version LIMIT_COUNT 1)
    endif()
  endforeach()
  if(NOT version STREQUAL MTS_VERSION)
    message(FATAL_ERROR "The dependency directory and your Mitsuba codebase have different version "
      "numbers! Your copy of Mitsuba has version ${MTS_VERSION}, whereas the dependencies have "
      "version ${version}. Please bring them into sync.")
  endif()

  list(APPEND CMAKE_PREFIX_PATH ${MTS_DEPENDENCIES_DIR})
  list(APPEND CMAKE_FRAMEWORK_PATH ${MTS_DEPENDENCIES_DIR}/frameworks)
  list(APPEND CMAKE_INCLUDE_PATH ${MTS_DEPENDENCIES_DIR}/include/libjpeg ${MTS_DEPENDENCIES_DIR}/include/libpng)
  # Ignore other locations that are specified by environment variables such as BOOST_ROOT
  set(CMAKE_FIND_USE_PACKAGE_ROOT_PATH OFF)
  set(CMAKE_FIND_USE_CMAKE_ENVIRONMENT_PATH OFF)

  # Ignore other installations of Boost. The precompiled version doesn't include all of the
  # libraries that FindBoost associates with Boost.Thread, but they aren't needed either
  set(Boost_NO_BOOST_CMAKE ON)
  foreach(name atomic chrono date_time)
    add_library(Boost::${name} INTERFACE IMPORTED)
  endforeach()
endif()

# ===== Required libraries =====

# Use libGL instead of libOpenGL and libGLX, which may be missing on other machines
set(OpenGL_GL_PREFERENCE LEGACY)
find_package(OpenGL REQUIRED)
find_package(Threads REQUIRED)
find_package(ZLIB REQUIRED)

if(MTS_DEPENDENCIES_DIR)
  # The remaining libraries must not come from elsewhere (e.g. Homebrew)
  set(CMAKE_FIND_USE_CMAKE_SYSTEM_PATH OFF)
  set(CMAKE_FIND_USE_SYSTEM_ENVIRONMENT_PATH OFF)
  # This also applies to their header files: use -I instead of -isystem, since
  # the compiler on macOS searches /usr/local/include in between
  set(CMAKE_NO_SYSTEM_FROM_IMPORTED ON)
endif()

find_package(Boost 1.44 REQUIRED COMPONENTS filesystem thread)
find_package(GLEWMX REQUIRED)
find_package(XercesC 3.0 REQUIRED)

find_path(EIGEN3_INCLUDE_DIR Eigen/Core PATH_SUFFIXES eigen3)
if(NOT EXISTS ${EIGEN3_INCLUDE_DIR}/Eigen/Core)
  message(FATAL_ERROR "Eigen 3.x is missing! (EIGEN3_INCLUDE_DIR=${EIGEN3_INCLUDE_DIR})")
endif()

# Recent versions of Clang can't compile Eigen 3.3 (which is part of the precompiled dependencies)
set(CMAKE_REQUIRED_INCLUDES ${EIGEN3_INCLUDE_DIR})
check_cxx_source_compiles("#include <Eigen/Core>\nint main() { }" EIGEN3_WORKS)
unset(CMAKE_REQUIRED_INCLUDES)
if(NOT EIGEN3_WORKS)
  unset(EIGEN3_WORKS CACHE)
  message(FATAL_ERROR "Your compiler is incompatible with the version of Eigen located in "
    "${EIGEN3_INCLUDE_DIR}. Please install a newer version and specify its location, e.g. "
    "-DEIGEN3_INCLUDE_DIR=/opt/homebrew/include/eigen3")
endif()

if(UNIX AND NOT APPLE)
  find_package(X11 REQUIRED)
  if(NOT TARGET X11::Xxf86vm)
    message(FATAL_ERROR "The X Video Mode extension library (libXxf86vm) is missing!")
  endif()
endif()

# ===== Optional libraries =====

find_package(PNG)
set_package_properties(PNG PROPERTIES PURPOSE "PNG image support")
find_package(JPEG)
set_package_properties(JPEG PROPERTIES PURPOSE "JPEG image support")
find_package(OpenEXR)
set_package_properties(OpenEXR PROPERTIES PURPOSE "OpenEXR image support")
find_package(FFTW3)
set_package_properties(FFTW3 PROPERTIES PURPOSE "Fast image convolution support")
find_package(ColladaDOM)
set_package_properties(ColladaDOM PROPERTIES PURPOSE "COLLADA importer")

if(MTS_DEPENDENCIES_DIR)
  include(BundledQt5)
else()
  find_package(Qt5 COMPONENTS Core Gui Network OpenGL Widgets Xml XmlPatterns)
endif()
set_package_properties(Qt5 PROPERTIES PURPOSE "Graphical user interface")

# The OpenMP implementation on macOS cannot be used (see platform.h)
if(NOT APPLE)
  find_package(OpenMP)
  set_package_properties(OpenMP PROPERTIES PURPOSE "Parallelization of some image and point set operations")
endif()

feature_summary(WHAT PACKAGES_NOT_FOUND QUIET_ON_EMPTY
  DESCRIPTION "Optional libraries that were not found:")
