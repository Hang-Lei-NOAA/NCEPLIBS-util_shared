# CMake file for the supvit utility in NCEPLIBS-util_shared.
add_executable(supvit supvit_modules.f supvit_main.f)
util_shared_fortran_flags(supvit R8)
target_link_libraries(supvit PRIVATE ${W3_LIBS_d})
util_shared_install(supvit)
