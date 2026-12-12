# This is the CMake file for the tests directory of
# NCEPLIBS-util_shared.

# Helper program that writes a small GRIB1 file.
add_executable(make_grib1 make_grib1.f90)
target_link_libraries(make_grib1 PRIVATE ${W3_LIBS_4} ${BACIO_LIB})

# Run a test script from this directory in the build directory.
function(util_shared_test name script)
  add_test(NAME ${name}
    COMMAND bash ${CMAKE_CURRENT_SOURCE_DIR}/${script} ${ARGN}
    WORKING_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR})
endfunction()

util_shared_test(test_overgridid run_overgridid_test.sh
  $<TARGET_FILE:make_grib1> $<TARGET_FILE:overgridid>)
util_shared_test(test_overdate_grib run_overdate_grib_test.sh
  $<TARGET_FILE:make_grib1> $<TARGET_FILE:overdate.grib>)
util_shared_test(test_webtitle run_webtitle_test.sh
  $<TARGET_FILE:webtitle>)
if(BUILD_ASCII2SHP)
  util_shared_test(test_ascii2shp run_ascii2shp_test.sh
    $<TARGET_FILE:ascii2shp>)
endif()
if(BUILD_BUFR_UTILS)
  # Helper program that writes a small BUFR file.
  add_executable(make_bufr make_bufr.f90)
  target_link_libraries(make_bufr PRIVATE ${BUFR_LIB_4_DA})
  util_shared_test(test_bufr_utils run_bufr_utils_test.sh
    $<TARGET_FILE:make_bufr> ${CMAKE_CURRENT_SOURCE_DIR}/testdx.tbl
    $<TARGET_FILE:debufr> $<TARGET_FILE:cwordsh>)
endif()
