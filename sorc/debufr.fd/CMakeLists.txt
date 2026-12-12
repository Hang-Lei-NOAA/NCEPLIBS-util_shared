# CMake file for the debufr utility in NCEPLIBS-util_shared.
#
# debufr has a C main program (cdebufr.c) that calls Fortran and
# NCEPLIBS-bufr routines. NCEPLIBS-bufr 12 changed the C entry points
# cobfl, ccbfl and crbmg, so ../bufr12_compat supplies the names used
# here when building against bufr >= 12.
add_executable(debufr cdebufr.c prtusage.c shtbinfo.f fdebufr.f openbt.f)
target_compile_definitions(debufr PRIVATE UNDERSCORE)
if(bufr_VERSION VERSION_GREATER_EQUAL 12.0.0)
  target_sources(debufr PRIVATE $<TARGET_OBJECTS:bufr12_compat>)
endif()

# Dynamic-allocation bufr library, as in the WCOSS2 build (bufr_4_DA).
target_link_libraries(debufr PRIVATE ${BUFR_LIB_4_DA})

# The program's main is in C, so link with the Fortran compiler
# but without the Fortran main program.
set_target_properties(debufr PROPERTIES LINKER_LANGUAGE Fortran)
if(CMAKE_Fortran_COMPILER_ID MATCHES "^(Intel|IntelLLVM)$")
  target_link_options(debufr PRIVATE -nofor-main)
elseif(CMAKE_Fortran_COMPILER_ID STREQUAL "NVHPC")
  target_link_options(debufr PRIVATE -Mnomain)
endif()
util_shared_install(debufr)
