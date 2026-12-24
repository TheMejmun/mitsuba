cmake_minimum_required(VERSION 3.16...4.5)

if(CMAKE_SOURCE_DIR STREQUAL CMAKE_BINARY_DIR)
  message(FATAL_ERROR "Please build Mitsuba in a separate directory: delete CMakeCache.txt and "
    "CMakeFiles, and then run 'cmake -S . -B build'.")
endif()

# FindBoost is needed for older versions of Boost, which don't come with a CMake package
if(POLICY CMP0167)
  cmake_policy(SET CMP0167 OLD)
endif()

# Determine Mitsuba's version number
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS include/mitsuba/core/version.h)
file(STRINGS include/mitsuba/core/version.h MTS_VERSION REGEX "#define MTS_VERSION ")
string(REGEX MATCH "[0-9.]+" MTS_VERSION "${MTS_VERSION}")

# ===== Default settings (the project() command would otherwise choose its own) =====

if(APPLE)
  set(CMAKE_OSX_DEPLOYMENT_TARGET 10.12 CACHE STRING "Oldest version of macOS that can run Mitsuba")
  set(MTS_APP_DIR Mitsuba.app)
else()
  set(MTS_APP_DIR dist)
endif()

# Install into the source tree by default. This is where the 'setpath' scripts look for Mitsuba
set(CMAKE_INSTALL_PREFIX ${CMAKE_CURRENT_SOURCE_DIR}/${MTS_APP_DIR} CACHE PATH "Installation directory")

get_property(MTS_MULTI_CONFIG GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if(NOT CMAKE_BUILD_TYPE AND NOT MTS_MULTI_CONFIG)
  set(CMAKE_BUILD_TYPE Release CACHE STRING "Release, Debug, RelWithDebInfo or MinSizeRel" FORCE)
endif()

project(mitsuba VERSION ${MTS_VERSION} LANGUAGES C CXX)

# ===== Directory layout =====

# The build and installation directories use the same layout: Mitsuba expects to
# find its libraries, plugins and data files at fixed locations relative to each other
if(APPLE)
  set(MTS_BIN_DIR Contents/MacOS)
  set(MTS_LIB_DIR Contents/Frameworks)
else()
  set(MTS_BIN_DIR .)
  set(MTS_LIB_DIR .)
endif()

set(MTS_OUTPUT_DIR ${PROJECT_BINARY_DIR}/${MTS_APP_DIR})
if(MTS_MULTI_CONFIG)
  string(APPEND MTS_OUTPUT_DIR "/$<CONFIG>")
endif()
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${MTS_OUTPUT_DIR}/${MTS_BIN_DIR})
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${MTS_OUTPUT_DIR}/${MTS_LIB_DIR})

# ===== Build configuration =====

list(APPEND CMAKE_MODULE_PATH ${PROJECT_SOURCE_DIR}/data/cmake)
include(CompilerSettings)
include(Dependencies)
include(Targets)

# ===== Build the support libraries =====

# Core support library
add_subdirectory(src/libcore)
# Rendering-related APIs
add_subdirectory(src/librender)
# Hardware acceleration
add_subdirectory(src/libhw)
# Bidirectional support library
add_subdirectory(src/libbidir)
# Python binding library
add_subdirectory(src/libpython)

# ===== Build the applications =====

# Command-line binaries
add_subdirectory(src/mitsuba)
# COLLADA converter
if(ColladaDOM_FOUND)
  add_subdirectory(src/converter)
endif()
# Qt-based GUI
if(Qt5_FOUND)
  add_subdirectory(src/mtsgui)
endif()

# ===== Build the plugins =====

# Utilities
add_subdirectory(src/utils)
# Surface scattering models
add_subdirectory(src/bsdfs)
# Phase functions
add_subdirectory(src/phase)
# Intersection shapes
add_subdirectory(src/shapes)
# Sample generators
add_subdirectory(src/samplers)
# Reconstruction filters
add_subdirectory(src/rfilters)
# Film implementations
add_subdirectory(src/films)
# Sensors
add_subdirectory(src/sensors)
# Emitters
add_subdirectory(src/emitters)
# Participating media
add_subdirectory(src/medium)
# Volumetric data sources
add_subdirectory(src/volume)
# Sub-surface integrators
add_subdirectory(src/subsurface)
# Texture types
add_subdirectory(src/textures)
# Integrators
add_subdirectory(src/integrators)
# Testcases
add_subdirectory(src/tests)

# Plugins that are developed outside of the main codebase (see data/plugin-starter-kit)
set(MTS_EXTERNAL_PLUGINS "" CACHE STRING "Additional directories with plugins, separated by semicolons")
foreach(dir ${MTS_EXTERNAL_PLUGINS})
  get_filename_component(dir ${dir} ABSOLUTE)
  get_filename_component(name ${dir} NAME)
  add_subdirectory(${dir} external/${name})
endforeach()

# ===== Install everything else that is needed at runtime =====

foreach(name ior microfacet schema)
  list(APPEND copy_commands COMMAND ${CMAKE_COMMAND} -E copy_directory
    ${PROJECT_SOURCE_DIR}/data/${name} ${MTS_OUTPUT_DIR}/data/${name})
  install(DIRECTORY data/${name} DESTINATION data)
endforeach()
if(WIN32 AND MTS_DEPENDENCIES_DIR)
  # Make it possible to run and debug Mitsuba without installing it
  file(GLOB dlls ${MTS_DEPENDENCIES_DIR}/lib/*.dll)
  list(APPEND copy_commands COMMAND ${CMAKE_COMMAND} -E copy_if_different ${dlls} ${MTS_OUTPUT_DIR})
endif()
add_custom_target(data ALL ${copy_commands} COMMENT "Copying data files" VERBATIM)

if(APPLE)
  configure_file(data/darwin/Info.plist.in Info.plist @ONLY)
  install(FILES ${PROJECT_BINARY_DIR}/Info.plist data/darwin/PkgInfo DESTINATION Contents)
  install(FILES data/darwin/Resources/mitsuba.icns DESTINATION Contents/Resources)
  install(DIRECTORY include DESTINATION Headers)
  if(MTS_DEPENDENCIES_DIR)
    install(DIRECTORY ${MTS_DEPENDENCIES_DIR}/lib/ DESTINATION ${MTS_LIB_DIR} USE_SOURCE_PERMISSIONS)
  endif()
elseif(WIN32)
  install(FILES data/windows/README.txt DESTINATION .)
  install(DIRECTORY include DESTINATION sdk)
  if(MTS_DEPENDENCIES_DIR)
    install(DIRECTORY ${MTS_DEPENDENCIES_DIR}/lib/ DESTINATION ${MTS_LIB_DIR} FILES_MATCHING PATTERN "*.dll")
  endif()
endif()

# ===== Create a package that can be distributed (via 'cpack') =====

set(CPACK_PACKAGE_FILE_NAME mitsuba-${MTS_VERSION})
if(APPLE)
  set(CPACK_GENERATOR DragNDrop)
  set(CPACK_PACKAGING_INSTALL_PREFIX /${MTS_APP_DIR})
elseif(WIN32)
  set(CPACK_GENERATOR ZIP)
else()
  set(CPACK_GENERATOR TGZ)
endif()
include(CPack)
