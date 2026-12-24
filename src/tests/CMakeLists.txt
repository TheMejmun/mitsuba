# Newly added testcases are picked up automatically
file(GLOB sources CONFIGURE_DEPENDS test_*.cpp)

foreach(source IN LISTS sources)
  get_filename_component(name ${source} NAME_WE)
  mts_add_plugin(${name} ${source})
  target_compile_definitions(${name} PRIVATE MTS_TESTCASE=1)
  if(name MATCHES "bidir")
    target_link_libraries(${name} PRIVATE mitsuba-bidir)
  endif()
endforeach()
