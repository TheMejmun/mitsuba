# Finds FFTW 3.x (including support for threads) and defines the target FFTW3::FFTW3

include(FindPackageHandleStandardArgs)

find_path(FFTW3_INCLUDE_DIR fftw3.h)
find_library(FFTW3_LIBRARY NAMES fftw3 libfftw3-3)
# Part of the main library on some platforms
find_library(FFTW3_THREADS_LIBRARY NAMES fftw3_threads)

find_package_handle_standard_args(FFTW3 REQUIRED_VARS FFTW3_LIBRARY FFTW3_INCLUDE_DIR)
mark_as_advanced(FFTW3_LIBRARY FFTW3_THREADS_LIBRARY FFTW3_INCLUDE_DIR)

if(FFTW3_FOUND AND NOT TARGET FFTW3::FFTW3)
  add_library(FFTW3::FFTW3 UNKNOWN IMPORTED)
  set_target_properties(FFTW3::FFTW3 PROPERTIES
    IMPORTED_LOCATION ${FFTW3_LIBRARY}
    INTERFACE_INCLUDE_DIRECTORIES ${FFTW3_INCLUDE_DIR})
  if(FFTW3_THREADS_LIBRARY)
    set_target_properties(FFTW3::FFTW3 PROPERTIES INTERFACE_LINK_LIBRARIES ${FFTW3_THREADS_LIBRARY})
  endif()
endif()
