set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

add_executable(mtsgui
  aboutdlg.cpp acknowledgmentdlg.cpp addserverdlg.cpp glwidget.cpp importdlg.cpp
  loaddlg.cpp locateresourcedlg.cpp logwidget.cpp main.cpp mainwindow.cpp preview.cpp
  previewsettingsdlg.cpp programsettingsdlg.cpp rendersettingsdlg.cpp save.cpp
  sceneimporter.cpp sceneinfodlg.cpp sceneloader.cpp server.cpp simdtonemap.cpp
  symlinks_auth.cpp tabbar.cpp test_simdtonemap.cpp updatedlg.cpp upgrade.cpp
  xmltreemodel.cpp resources.qrc)

# The generated ui_*.h files refer to some of the headers in this directory
target_include_directories(mtsgui PRIVATE .)
target_link_libraries(mtsgui PRIVATE
  mitsuba-hw mitsuba-render OpenGL::GL
  Qt5::Core Qt5::Gui Qt5::Network Qt5::OpenGL Qt5::Widgets Qt5::Xml Qt5::XmlPatterns)
if(TARGET converter)
  target_link_libraries(mtsgui PRIVATE converter)
endif()

if(NOT MSVC)
  # Don't disable the assertions of Qt in release builds
  target_compile_options(mtsgui PRIVATE -UQT_NO_DEBUG)
endif()

if(APPLE)
  set_target_properties(mtsgui PROPERTIES INSTALL_RPATH "@executable_path/../Frameworks")
  find_library(BWTOOLKIT_FRAMEWORK BWToolkitFramework)
  target_sources(mtsgui PRIVATE previewsettingsdlg_cocoa.cpp previewsettingsdlg_cocoa_impl.mm)
  target_link_libraries(mtsgui PRIVATE ${BWTOOLKIT_FRAMEWORK}
    "-framework Cocoa" "-framework CoreFoundation" "-framework Security")

  # Helper application, which creates symbolic links to the command-line binaries
  add_executable(symlinks_install symlinks_install.c)
  install(TARGETS symlinks_install RUNTIME DESTINATION ${MTS_BIN_DIR})

  install(FILES ${PROJECT_SOURCE_DIR}/data/darwin/PreviewSettings.nib DESTINATION Contents/Resources)
  if(MTS_DEPENDENCIES_DIR)
    # Make the application independent of the 'dependencies' directory
    install(DIRECTORY ${MTS_DEPENDENCIES_DIR}/frameworks/ DESTINATION ${MTS_LIB_DIR}
      USE_SOURCE_PERMISSIONS PATTERN Headers EXCLUDE PATTERN libqcocoa.dylib EXCLUDE)
    install(PROGRAMS ${MTS_DEPENDENCIES_DIR}/frameworks/libqcocoa.dylib
      DESTINATION ${MTS_BIN_DIR}/platforms)
    install(FILES ${PROJECT_SOURCE_DIR}/data/darwin/qt.conf DESTINATION Contents/Resources)
  endif()
elseif(WIN32)
  set_target_properties(mtsgui PROPERTIES WIN32_EXECUTABLE ON)
  target_compile_definitions(mtsgui PRIVATE MTSGUI_STATIC_QFILEDIALOG=1)
  target_sources(mtsgui PRIVATE ${PROJECT_SOURCE_DIR}/data/windows/mitsuba_res.rc)
else()
  target_link_libraries(mtsgui PRIVATE X11::X11)
endif()

install(TARGETS mtsgui RUNTIME DESTINATION ${MTS_BIN_DIR})
