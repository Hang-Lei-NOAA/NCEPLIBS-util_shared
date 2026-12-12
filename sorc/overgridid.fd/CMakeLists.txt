# CMake file for the overgridid utility in NCEPLIBS-util_shared.
add_executable(overgridid overgridid.f)
target_link_libraries(overgridid PRIVATE ${W3_LIBS_4} ${BACIO_LIB})
util_shared_install(overgridid)
