# CMake file for the cwordsh utility in NCEPLIBS-util_shared.
add_executable(cwordsh cwordsh.f)
target_link_libraries(cwordsh PRIVATE ${W3_LIBS_4} ${BUFR_LIB_4})
if(bufr_VERSION VERSION_GREATER_EQUAL 12.0.0)
  # bufr 12 changed the C entry points cobfl, ccbfl, crbmg and cwbmg.
  target_sources(cwordsh PRIVATE $<TARGET_OBJECTS:bufr12_compat>)
endif()
util_shared_install(cwordsh)
