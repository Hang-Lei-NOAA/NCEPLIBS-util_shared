# CMake file for the bull2seq utility in NCEPLIBS-util_shared.
add_executable(bull2seq BULL2SEQ.f BULSIZE.f FILE_SIZE.f FNDGRB0.f FNDGRB1.f FNDGRDJ.f)
util_shared_fortran_flags(bull2seq BIG_ENDIAN I8 R8)
target_link_libraries(bull2seq PRIVATE ${W3_LIBS_8})
util_shared_install(bull2seq)
