# CMake file for the overdate.grib utility in NCEPLIBS-util_shared.
add_executable(overdate.grib overdate.grib.f)
target_link_libraries(overdate.grib PRIVATE ${W3_LIBS_4} ${BACIO_LIB})
util_shared_install(overdate.grib)
