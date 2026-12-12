# CMake file for the bullproi utility in NCEPLIBS-util_shared.
add_executable(bullproi bullproi.f)
util_shared_fortran_flags(bullproi BIG_ENDIAN I8 R8)
target_link_libraries(bullproi PRIVATE ${W3_LIBS_8})
util_shared_install(bullproi)
