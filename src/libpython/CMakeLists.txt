# Every version of Python requires a separate build of the bindings
set(MTS_PYTHON_VERSIONS auto CACHE STRING
  "Versions of Python to build bindings for, e.g. \"2.7;3.6\" (auto: all that are available)")

if(MTS_PYTHON_VERSIONS STREQUAL "auto")
  set(versions 2.6 2.7 3.0 3.1 3.2 3.3 3.4 3.5 3.6)
else()
  set(versions ${MTS_PYTHON_VERSIONS})
endif()

# Recent versions of Clang can't compile Boost.Python before version 1.81
set(CMAKE_REQUIRED_INCLUDES ${Boost_INCLUDE_DIRS})
check_cxx_source_compiles("#include <boost/numeric/conversion/cast.hpp>
  int main() { return boost::numeric_cast<int>(0.0); }" MTS_BOOST_PYTHON_WORKS)
if(NOT MTS_BOOST_PYTHON_WORKS AND MTS_PYTHON_VERSIONS STREQUAL "auto")
  unset(MTS_BOOST_PYTHON_WORKS CACHE)
  message(STATUS "Not building the Python bindings: your compiler is incompatible with Boost ${Boost_VERSION_STRING}")
  return()
endif()

if(Boost_DIR)
  # The CMake package of Boost 1.70 and newer only supports a single version of Python. Search
  # for the libraries of the same installation without using it
  set(Boost_NO_BOOST_CMAKE ON)
  set(Boost_NO_WARN_NEW_VERSIONS ON)
  set(Boost_INCLUDE_DIR ${Boost_INCLUDE_DIRS})
  get_filename_component(Boost_LIBRARY_DIR ${Boost_DIR}/../.. ABSOLUTE)
endif()

set(found OFF)
foreach(version IN LISTS versions)
  string(REPLACE "." "" tag ${version})
  string(REGEX REPLACE "\\..*" "" major ${version})

  # Find the header files, and make sure that they belong to the right version of Python
  find_path(PYTHON${tag}_INCLUDE_DIR Python.h
    PATHS ${CMAKE_OSX_SYSROOT}/System/Library/Frameworks/Python.framework/Versions/${version}/Headers
    PATH_SUFFIXES python${version} python${version}m python${tag})
  mark_as_advanced(PYTHON${tag}_INCLUDE_DIR)
  set(header_version "")
  if(PYTHON${tag}_INCLUDE_DIR)
    file(STRINGS ${PYTHON${tag}_INCLUDE_DIR}/patchlevel.h header_version REGEX "PY_VERSION ")
  endif()

  # Find a suitable version of Boost.Python. Older releases use the names 'boost_python' (Python 2)
  # and 'boost_python3' instead of e.g. 'boost_python27'
  string(REPLACE "python2" "python" old_name python${major})
  set(boost_python "")
  if(header_version MATCHES "\"${version}\\.")
    foreach(name python${tag} ${old_name})
      find_package(Boost QUIET COMPONENTS ${name})
      if(TARGET Boost::${name})
        set(boost_python Boost::${name})
        break()
      endif()
    endforeach()
  endif()

  if(boost_python)
    message(STATUS "Building bindings for Python ${version}")
    set(found ON)
  elseif(MTS_PYTHON_VERSIONS STREQUAL "auto")
    continue()
  else()
    message(FATAL_ERROR "The headers of Python ${version} or a matching version of Boost.Python "
      "are missing!")
  endif()

  set(libraries mitsuba-bidir mitsuba-hw mitsuba-render)
  if(UNIX AND NOT APPLE)
    # Ensure that all core Mitsuba libraries are loaded when the module is used in Python
    set(libraries -Wl,--no-as-needed ${libraries} -Wl,--as-needed)
  endif()

  set(target mitsuba_python${version})
  add_library(${target} MODULE core.cpp render.cpp)
  mts_relax_compiler_settings(${target})
  target_compile_definitions(${target} PRIVATE MTS_BUILD_MODULE=MTS_MODULE_PYTHON)
  target_include_directories(${target} SYSTEM PRIVATE ${PYTHON${tag}_INCLUDE_DIR})
  target_link_libraries(${target} PRIVATE ${libraries} ${boost_python})
  set_target_properties(${target} PROPERTIES
    OUTPUT_NAME mitsuba
    PREFIX ""
    LIBRARY_OUTPUT_DIRECTORY ${MTS_OUTPUT_DIR}/python/${version})

  if(WIN32)
    # Create an OBJ file with many addressable sections (or compilation may fail on Windows)
    target_compile_options(${target} PRIVATE /bigobj)
    find_library(PYTHON${tag}_LIBRARY python${tag})
    mark_as_advanced(PYTHON${tag}_LIBRARY)
    target_link_libraries(${target} PRIVATE ${PYTHON${tag}_LIBRARY})
    # The import libraries of the different versions are created in the same directory
    set_target_properties(${target} PROPERTIES SUFFIX .pyd ARCHIVE_OUTPUT_NAME ${target})
  else()
    # Python has serious aliasing issues. Disable -fstrict-aliasing only for this library
    target_compile_options(${target} PRIVATE -fno-strict-aliasing -fno-tree-vectorize)
    # The symbols of the Python library will be resolved when the module is imported
    # into a running interpreter
    if(APPLE)
      target_link_options(${target} PRIVATE -undefined dynamic_lookup LINKER:-x)
      set_target_properties(${target} PROPERTIES INSTALL_RPATH "@loader_path/../../Contents/Frameworks")
    else()
      target_link_options(${target} PRIVATE LINKER:-s)
      set_target_properties(${target} PROPERTIES INSTALL_RPATH "$ORIGIN/../..")
    endif()
  endif()

  install(TARGETS ${target} LIBRARY DESTINATION python/${version})
endforeach()

if(NOT found AND MTS_PYTHON_VERSIONS STREQUAL "auto")
  message(STATUS "Not building the Python bindings: no suitable version of Python and Boost.Python "
    "was found (see MTS_PYTHON_VERSIONS)")
endif()
