# CMake file for the ascii2shp utility in NCEPLIBS-util_shared.
#
# As in the WCOSS2 build, ascii2shp is built from arcview1/ and
# linked with the shapelib routines in arcview2/.
add_library(shp STATIC
  arcview2/shpopen.c
  arcview2/shptree.c
  arcview2/dbfopen.c)
target_include_directories(shp PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/arcview2)

add_executable(ascii2shp arcview1/ascii2shp.c arcview1/utils.c)
target_include_directories(ascii2shp PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/arcview1)
target_link_libraries(ascii2shp PRIVATE shp)
if(NOT WIN32)
  target_link_libraries(ascii2shp PRIVATE m)
endif()
util_shared_install(ascii2shp)
