# The precompiled dependencies include a stripped-down copy of Qt 5 that lacks the usual CMake
# packages. This file defines the targets that they would provide

set(Qt5_FOUND TRUE)

# CMake's support for moc, uic and rcc needs to know the version
file(STRINGS ${MTS_DEPENDENCIES_DIR}/include/QtCore/qconfig.h version REGEX "QT_VERSION_STR")
string(REGEX MATCH "([0-9]+)\\.([0-9]+)\\.[0-9]+" Qt5_VERSION "${version}")
set(Qt5Core_VERSION_MAJOR ${CMAKE_MATCH_1})
set(Qt5Core_VERSION_MINOR ${CMAKE_MATCH_2})
message(STATUS "Using the precompiled version of Qt (${Qt5_VERSION})")

foreach(name moc rcc uic)
  add_executable(Qt5::${name} IMPORTED)
  set_target_properties(Qt5::${name} PROPERTIES
    IMPORTED_LOCATION ${MTS_DEPENDENCIES_DIR}/bin/${name}${CMAKE_EXECUTABLE_SUFFIX})
endforeach()

foreach(name Core Gui Network OpenGL Widgets Xml XmlPatterns)
  add_library(Qt5::${name} SHARED IMPORTED)
  set_target_properties(Qt5::${name} PROPERTIES
    INTERFACE_INCLUDE_DIRECTORIES
      "${MTS_DEPENDENCIES_DIR}/include;${MTS_DEPENDENCIES_DIR}/include/Qt${name}")
  if(APPLE)
    set_target_properties(Qt5::${name} PROPERTIES
      IMPORTED_LOCATION ${MTS_DEPENDENCIES_DIR}/frameworks/Qt${name}.framework/Qt${name})
  else()
    set_target_properties(Qt5::${name} PROPERTIES
      IMPORTED_LOCATION ${MTS_DEPENDENCIES_DIR}/lib/Qt5${name}.dll
      IMPORTED_IMPLIB ${MTS_DEPENDENCIES_DIR}/lib/Qt5${name}.lib)
  endif()
endforeach()

if(WIN32)
  # Provides the WinMain() function of graphical applications
  set_target_properties(Qt5::Core PROPERTIES
    INTERFACE_LINK_LIBRARIES ${MTS_DEPENDENCIES_DIR}/lib/qtmain.lib)
endif()
