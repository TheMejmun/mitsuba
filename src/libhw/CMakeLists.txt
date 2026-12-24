mts_add_library(mitsuba-hw HW
  session.cpp device.cpp gputexture.cpp gpugeometry.cpp gpuprogram.cpp renderer.cpp
  glrenderer.cpp glprogram.cpp glgeometry.cpp gltexture.cpp gpusync.cpp glsync.cpp vpl.cpp
  font.cpp viewer.cpp basicshader.cpp shadow.cpp)

# Platform-specific components
if(APPLE)
  target_sources(mitsuba-hw PRIVATE nsglsession.mm nsgldevice.mm nsglrenderer.mm)
  target_link_libraries(mitsuba-hw PRIVATE "-framework Cocoa")
elseif(WIN32)
  target_sources(mitsuba-hw PRIVATE wglsession.cpp wgldevice.cpp wglrenderer.cpp)
else()
  target_sources(mitsuba-hw PRIVATE x11session.cpp x11device.cpp glxdevice.cpp glxrenderer.cpp)
  target_link_libraries(mitsuba-hw PRIVATE X11::X11 X11::Xxf86vm)
endif()

target_link_libraries(mitsuba-hw
  PUBLIC mitsuba-render
  PRIVATE GLEWMX::GLEWMX OpenGL::GL OpenGL::GLU)
