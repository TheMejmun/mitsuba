# Finds the multi-context version of the OpenGL Extension Wrangler (GLEW-MX),
# which was part of GLEW up to version 1.13, and defines the target GLEWMX::GLEWMX

include(FindPackageHandleStandardArgs)

# Mitsuba expects the header file to be located next to the OpenGL ones
if(APPLE)
  set(header OpenGL/glew.h)
else()
  set(header GL/glew.h)
endif()

find_path(GLEWMX_INCLUDE_DIR ${header})
find_library(GLEWMX_LIBRARY NAMES GLEWmx glew32mx)

if(GLEWMX_INCLUDE_DIR)
  # The header file of newer versions would also be found, but it lacks this type
  file(STRINGS ${GLEWMX_INCLUDE_DIR}/${header} GLEWMX_CONTEXT_TYPE REGEX "GLEWContext;" LIMIT_COUNT 1)
endif()

find_package_handle_standard_args(GLEWMX REQUIRED_VARS
  GLEWMX_LIBRARY GLEWMX_INCLUDE_DIR GLEWMX_CONTEXT_TYPE)
mark_as_advanced(GLEWMX_LIBRARY GLEWMX_INCLUDE_DIR)

if(GLEWMX_FOUND AND NOT TARGET GLEWMX::GLEWMX)
  add_library(GLEWMX::GLEWMX UNKNOWN IMPORTED)
  set_target_properties(GLEWMX::GLEWMX PROPERTIES
    IMPORTED_LOCATION ${GLEWMX_LIBRARY}
    INTERFACE_INCLUDE_DIRECTORIES ${GLEWMX_INCLUDE_DIR}
    INTERFACE_COMPILE_DEFINITIONS GLEW_MX)
endif()
