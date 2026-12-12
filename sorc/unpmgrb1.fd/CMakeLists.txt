# CMake file for the unpmgrb1 utility in NCEPLIBS-util_shared.
add_executable(unpmgrb1 SORT_BULLS.f UNPMGRB1.f)
util_shared_fortran_flags(unpmgrb1 BIG_ENDIAN I8 R8)
target_link_libraries(unpmgrb1 PRIVATE ${W3_LIBS_8})
util_shared_install(unpmgrb1)
