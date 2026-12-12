# CMake file for the mkgrb25 utility in NCEPLIBS-util_shared.
add_executable(mkgrb25 ED0TO1.f F25X25.f F5TO25.f FORMGLBE.f FORMGLBU.f GETBUL.f MKGRB25.f PRTSUM.f REGRIB2.f SAVBUL.f SETUP.f UVPOLE.f)
util_shared_fortran_flags(mkgrb25 BIG_ENDIAN I8 R8)
target_link_libraries(mkgrb25 PRIVATE ${W3_LIBS_8})
util_shared_install(mkgrb25)
