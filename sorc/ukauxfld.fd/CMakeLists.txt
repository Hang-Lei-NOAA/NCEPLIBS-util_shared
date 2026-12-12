# CMake file for the ukauxfld utility in NCEPLIBS-util_shared.
add_executable(ukauxfld ukauxfld.f)
util_shared_fortran_flags(ukauxfld BIG_ENDIAN I8 R8)
target_link_libraries(ukauxfld PRIVATE ${W3_LIBS_8} ${BACIO_LIB})
util_shared_install(ukauxfld)
