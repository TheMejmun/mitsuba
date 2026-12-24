mts_add_plugin(mfilm mfilm.cpp cnpy.cpp)
mts_add_plugin(ldrfilm ldrfilm.cpp)
mts_add_plugin(hdrfilm hdrfilm.cpp)

if(OpenEXR_FOUND)
  mts_add_plugin(tiledhdrfilm tiledhdrfilm.cpp LIBS OpenEXR::IlmImf)
endif()
