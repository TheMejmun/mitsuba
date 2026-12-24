# Finds COLLADA DOM 2.4 or newer and defines the target ColladaDOM::ColladaDOM

include(FindPackageHandleStandardArgs)

find_path(ColladaDOM_INCLUDE_DIR dae.h PATH_SUFFIXES collada-dom2.5 collada-dom2.4 collada-dom)
find_library(ColladaDOM_LIBRARY NAMES
  collada-dom2.5-dp collada-dom2.4-dp collada14dom24 libcollada14dom24)

find_package_handle_standard_args(ColladaDOM REQUIRED_VARS ColladaDOM_LIBRARY ColladaDOM_INCLUDE_DIR)
mark_as_advanced(ColladaDOM_LIBRARY ColladaDOM_INCLUDE_DIR)

if(ColladaDOM_FOUND AND NOT TARGET ColladaDOM::ColladaDOM)
  add_library(ColladaDOM::ColladaDOM UNKNOWN IMPORTED)
  set_target_properties(ColladaDOM::ColladaDOM PROPERTIES
    IMPORTED_LOCATION ${ColladaDOM_LIBRARY}
    INTERFACE_INCLUDE_DIRECTORIES "${ColladaDOM_INCLUDE_DIR};${ColladaDOM_INCLUDE_DIR}/1.4"
    INTERFACE_COMPILE_DEFINITIONS COLLADA_DOM_2_4)
endif()
