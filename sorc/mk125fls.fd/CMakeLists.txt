# CMake file for the mk125fls utility in NCEPLIBS-util_shared.
add_executable(mk125fls CALCMLQC.f COMB.f INTCOLS.f INTERP.f INTROWS.f REGRIB.f TG_LL.f TG_TO_LL.f mk125fls.f)
util_shared_fortran_flags(mk125fls BIG_ENDIAN I8 R8)
target_link_libraries(mk125fls PRIVATE ${W3_LIBS_8})
util_shared_install(mk125fls)
