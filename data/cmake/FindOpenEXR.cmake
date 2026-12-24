# Finds OpenEXR 2.x and defines the targets OpenEXR::Half (half precision numbers)
# and OpenEXR::IlmImf (file format)

include(FindPackageHandleStandardArgs)

find_path(OpenEXR_INCLUDE_DIR ImfRgba.h PATH_SUFFIXES OpenEXR)
foreach(name Half Iex Imath IlmThread IlmImf)
  find_library(OpenEXR_${name}_LIBRARY ${name})
  list(APPEND OpenEXR_LIBRARY_VARS OpenEXR_${name}_LIBRARY)
endforeach()

find_package_handle_standard_args(OpenEXR REQUIRED_VARS ${OpenEXR_LIBRARY_VARS} OpenEXR_INCLUDE_DIR)
mark_as_advanced(${OpenEXR_LIBRARY_VARS} OpenEXR_INCLUDE_DIR)

if(OpenEXR_FOUND AND NOT TARGET OpenEXR::Half)
  foreach(name Half IlmImf)
    add_library(OpenEXR::${name} UNKNOWN IMPORTED)
    set_target_properties(OpenEXR::${name} PROPERTIES
      IMPORTED_LOCATION ${OpenEXR_${name}_LIBRARY}
      INTERFACE_INCLUDE_DIRECTORIES ${OpenEXR_INCLUDE_DIR})
    if(WIN32)
      set_target_properties(OpenEXR::${name} PROPERTIES INTERFACE_COMPILE_DEFINITIONS OPENEXR_DLL)
    endif()
  endforeach()
  set_target_properties(OpenEXR::IlmImf PROPERTIES INTERFACE_LINK_LIBRARIES
    "OpenEXR::Half;${OpenEXR_Iex_LIBRARY};${OpenEXR_Imath_LIBRARY};${OpenEXR_IlmThread_LIBRARY}")
endif()
