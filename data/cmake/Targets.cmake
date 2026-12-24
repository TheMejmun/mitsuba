# Helper functions for defining the different kinds of targets

# mts_add_library(<name> <module> <source>...)
#
# Add one of the support libraries, where <module> is its name in the MTS_MODULE_* macros
function(mts_add_library name module)
  add_library(${name} SHARED ${ARGN})
  target_compile_definitions(${name} PRIVATE MTS_BUILD_MODULE=MTS_MODULE_${module})
  set_target_properties(${name} PROPERTIES PREFIX lib)
  install(TARGETS ${name}
    RUNTIME DESTINATION ${MTS_LIB_DIR}
    LIBRARY DESTINATION ${MTS_LIB_DIR}
    ARCHIVE DESTINATION sdk/lib)
endfunction()

# mts_add_plugin(<name> <source>... [LIBS <library>...])
#
# Add a plugin, which can optionally be linked against additional libraries
function(mts_add_plugin name)
  cmake_parse_arguments(PARSE_ARGV 1 arg "" "" LIBS)
  add_library(${name} MODULE ${arg_UNPARSED_ARGUMENTS})
  target_link_libraries(${name} PRIVATE mitsuba-hw mitsuba-render ${arg_LIBS})
  set_target_properties(${name} PROPERTIES
    PREFIX ""
    SUFFIX ${CMAKE_SHARED_LIBRARY_SUFFIX}
    LIBRARY_OUTPUT_DIRECTORY ${MTS_OUTPUT_DIR}/plugins
    FOLDER plugins)
  install(TARGETS ${name} LIBRARY DESTINATION plugins)
endfunction()

# mts_add_executable(<name> <source>...)
#
# Add a command-line application
function(mts_add_executable name)
  add_executable(${name} ${ARGN})
  target_link_libraries(${name} PRIVATE mitsuba-hw mitsuba-render)
  if(APPLE)
    set_target_properties(${name} PROPERTIES INSTALL_RPATH "@executable_path/../Frameworks")
  elseif(WIN32)
    # Convert the command line arguments from UTF-16 to UTF-8
    target_sources(${name} PRIVATE ${PROJECT_SOURCE_DIR}/data/windows/wmain_stub.cpp)
  endif()
  install(TARGETS ${name} RUNTIME DESTINATION ${MTS_BIN_DIR})
endfunction()

# mts_relax_compiler_settings(<target>)
#
# Go easy on the compiler flags when compiling heavily templated code (Boost::Spirit
# parsers, Boost::Python bindings, etc.), which doesn't necessarily have to be that fast
function(mts_relax_compiler_settings target)
  if(MSVC)
    set_target_properties(${target} PROPERTIES INTERPROCEDURAL_OPTIMIZATION_RELEASE OFF)
  else()
    target_compile_options(${target} PRIVATE -g0 $<$<NOT:$<CONFIG:Debug>>:-Os>)
  endif()
endfunction()
