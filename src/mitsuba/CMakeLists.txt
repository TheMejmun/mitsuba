mts_add_executable(mitsuba mitsuba.cpp)
mts_add_executable(mtssrv mtssrv.cpp)
mts_add_executable(mtsutil mtsutil.cpp)

if(APPLE)
  # On OSX, we need this stub to access OpenGL from the command line
  target_sources(mtsutil PRIVATE darwin_stub.mm)
  target_link_libraries(mtsutil PRIVATE "-framework Cocoa")
endif()
