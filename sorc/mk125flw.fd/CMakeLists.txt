# CMake file for the mk125flw utility in NCEPLIBS-util_shared.
add_executable(mk125flw CALCMLQC.f COMB.f INTCOLS.f INTERP.f INTROWS.f REGRIB.f TG_LL_UV.f TG_TO_LL.f mk125flw.f)
util_shared_fortran_flags(mk125flw BIG_ENDIAN I8 R8)
target_link_libraries(mk125flw PRIVATE ${W3_LIBS_8})
util_shared_install(mk125flw)
