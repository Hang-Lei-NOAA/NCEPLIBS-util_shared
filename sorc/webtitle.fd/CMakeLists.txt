# CMake file for the webtitle utility in NCEPLIBS-util_shared.
add_executable(webtitle webtitle.f)
target_link_libraries(webtitle PRIVATE ${W3_LIBS_4})
util_shared_install(webtitle)
