mts_add_library(mitsuba-core CORE
  class.cpp object.cpp statistics.cpp thread.cpp brent.cpp logger.cpp appender.cpp
  formatter.cpp lock.cpp qmc.cpp random.cpp timer.cpp util.cpp properties.cpp half.cpp
  transform.cpp spectrum.cpp aabb.cpp stream.cpp math.cpp fstream.cpp plugin.cpp
  triangle.cpp bitmap.cpp fmtconv.cpp serialization.cpp sstream.cpp cstream.cpp
  mstream.cpp sched.cpp sched_remote.cpp sshstream.cpp zstream.cpp shvector.cpp
  fresolver.cpp rfilter.cpp quad.cpp mmap.cpp chisquare.cpp warp.cpp vmf.cpp tls.cpp
  ssemath.cpp spline.cpp track.cpp)

# Platform-specific components
if(APPLE)
  target_sources(mitsuba-core PRIVATE platform_darwin.mm)
  target_link_libraries(mitsuba-core PRIVATE "-framework Cocoa")
elseif(WIN32)
  target_sources(mitsuba-core PRIVATE getopt.c)
  target_link_libraries(mitsuba-core PUBLIC ws2_32 PRIVATE psapi)
endif()

target_compile_definitions(mitsuba-core PUBLIC ${MTS_DEFINITIONS})
target_include_directories(mitsuba-core PUBLIC ${PROJECT_SOURCE_DIR}/include ${EIGEN3_INCLUDE_DIR})
target_link_libraries(mitsuba-core
  PUBLIC Boost::filesystem Boost::thread Threads::Threads ZLIB::ZLIB
  PRIVATE ${CMAKE_DL_LIBS})

if(OpenMP_CXX_FOUND)
  target_link_libraries(mitsuba-core PUBLIC OpenMP::OpenMP_CXX)
endif()

# Image formats and convolution
if(PNG_FOUND)
  target_compile_definitions(mitsuba-core PUBLIC MTS_HAS_LIBPNG=1)
  target_link_libraries(mitsuba-core PRIVATE PNG::PNG)
  if(APPLE AND MTS_DEPENDENCIES_DIR)
    # The install name of the precompiled version doesn't match its filename
    add_custom_command(TARGET mitsuba-core POST_BUILD COMMAND ${CMAKE_INSTALL_NAME_TOOL}
      -change @rpath/libpng16.16.dylib @rpath/libpng16.dylib $<TARGET_FILE:mitsuba-core>)
  endif()
endif()
if(JPEG_FOUND)
  target_compile_definitions(mitsuba-core PUBLIC MTS_HAS_LIBJPEG=1)
  target_link_libraries(mitsuba-core PRIVATE JPEG::JPEG)
endif()
if(OpenEXR_FOUND)
  target_compile_definitions(mitsuba-core PUBLIC MTS_HAS_OPENEXR=1)
  target_link_libraries(mitsuba-core PUBLIC OpenEXR::Half PRIVATE OpenEXR::IlmImf)
endif()
if(FFTW3_FOUND)
  target_compile_definitions(mitsuba-core PUBLIC MTS_HAS_FFTW=1)
  target_link_libraries(mitsuba-core PRIVATE FFTW3::FFTW3)
endif()
