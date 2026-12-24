# Geometry converter, which is also used by the graphical user interface
add_library(converter STATIC collada.cpp converter.cpp obj.cpp)
target_compile_definitions(converter INTERFACE MTS_HAS_COLLADA=1)
target_link_libraries(converter
  PUBLIC mitsuba-hw mitsuba-render
  PRIVATE ColladaDOM::ColladaDOM OpenGL::GL OpenGL::GLU)

mts_add_executable(mtsimport mtsimport.cpp)
target_link_libraries(mtsimport PRIVATE converter)

if(APPLE)
  # On OSX, we need this stub to access OpenGL from the command line
  target_sources(mtsimport PRIVATE ../mitsuba/darwin_stub.mm)
  target_link_libraries(mtsimport PRIVATE "-framework Cocoa")
endif()
