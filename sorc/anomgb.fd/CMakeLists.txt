# CMake file for the anomgb utility in NCEPLIBS-util_shared.
#
# anomgb_ipxwafs2.f90 holds the GRIB1 version of IPXWAFS2 (from
# NCEPLIBS-ip 3.3.3); ip >= 4.0.0 only provides a GRIB2 version.
add_executable(anomgb anomgb.f anomgb_ipxwafs2.f90)
set_source_files_properties(anomgb.f PROPERTIES Fortran_PREPROCESS ON)
util_shared_fortran_flags(anomgb BIG_ENDIAN R8)
target_link_libraries(anomgb PRIVATE ${W3_LIBS_d} ip::ip_d ${BACIO_LIB})
if(ip_VERSION VERSION_LESS 5.0.0)
  target_link_libraries(anomgb PRIVATE sp::sp_d)
endif()
if(ip_VERSION VERSION_GREATER_EQUAL 4.0.0)
  # ip >= 4.0.0 provides ipolates/ipolatev through module ip_mod.
  target_compile_definitions(anomgb PRIVATE USEIPMOD)
endif()
util_shared_install(anomgb)
