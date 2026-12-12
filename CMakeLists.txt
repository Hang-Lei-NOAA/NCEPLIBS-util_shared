# This is the main CMake file for NCEPLIBS-util_shared.
#
# util_shared is a collection of NCEP production utilities (anomgb,
# ascii2shp, bull2seq, bullproi, cwordsh, debufr, mk125fls, mk125flw,
# mkgrb25, overdate.grib, overgridid, supvit, ukauxfld, unpmgrb1,
# webtitle) plus the ush scripts, fix and parm files used with them.
#
# The library dependencies follow the WCOSS2 build of util_shared
# 1.4.0 (bacio 2.4.1, w3emc 2.7.3, w3nco 2.4.1, ip 3.3.3, sp 2.3.3 and
# bufr 11.4.0). With current NCEPLIBS releases w3nco is part of
# w3emc (>= 2.10.0) and sp is part of ip (>= 5.0.0), so those two are
# only searched for when an older w3emc or ip is found.
cmake_minimum_required(VERSION 3.18)

# Read the current version number from file VERSION.
file(STRINGS "VERSION" pVersion)

project(util_shared VERSION ${pVersion} LANGUAGES C Fortran)

include(GNUInstallDirs)

# Handle user build options.
option(BUILD_ANOMGB "Build anomgb (requires NCEPLIBS-ip)" ON)
option(BUILD_ASCII2SHP "Build ascii2shp" ON)
option(BUILD_BUFR_UTILS "Build the utilities that need NCEPLIBS-bufr (cwordsh, debufr)" ON)
option(INSTALL_SCRIPTS "Install the ush scripts and the fix and parm files" ON)

# Handle build type.
if(NOT CMAKE_BUILD_TYPE MATCHES "^(Debug|Release|RelWithDebInfo|MinSizeRel)$")
  message(STATUS "Setting build type to 'Release' as none was specified.")
  set(CMAKE_BUILD_TYPE
    "Release"
    CACHE STRING "Choose the type of build." FORCE)
  set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS "Debug" "Release"
    "MinSizeRel" "RelWithDebInfo")
endif()

# Common compiler flags, as used for the WCOSS2 build (-O3 -g).
if(CMAKE_C_COMPILER_ID MATCHES "^(Intel|IntelLLVM)$")
  set(CMAKE_C_FLAGS "-g ${CMAKE_C_FLAGS}")
  set(CMAKE_C_FLAGS_RELEASE "-O3")
elseif(CMAKE_C_COMPILER_ID MATCHES "^(GNU|Clang|AppleClang)$")
  set(CMAKE_C_FLAGS "-g ${CMAKE_C_FLAGS}")
  set(CMAKE_C_FLAGS_DEBUG "-ggdb -Wall")
endif()

if(CMAKE_Fortran_COMPILER_ID MATCHES "^(Intel|IntelLLVM)$")
  set(CMAKE_Fortran_FLAGS "-g -assume noold_ldout_format ${CMAKE_Fortran_FLAGS}")
  set(CMAKE_Fortran_FLAGS_RELEASE "-O3")
elseif(CMAKE_Fortran_COMPILER_ID STREQUAL "GNU")
  set(CMAKE_Fortran_FLAGS "-g -fno-range-check ${CMAKE_Fortran_FLAGS}")
  set(CMAKE_Fortran_FLAGS_DEBUG "-ggdb -Wall")
  if(CMAKE_Fortran_COMPILER_VERSION VERSION_GREATER_EQUAL 10)
    set(CMAKE_Fortran_FLAGS "${CMAKE_Fortran_FLAGS} -fallow-argument-mismatch")
  endif()
endif()

# Per-target flags (byte order, default integer/real size).
include(cmake/UtilSharedFlags.cmake)

# Dependencies.
#
# bacio: 2.4.x provides bacio::bacio_4 and bacio::bacio_8; 2.5.0 and
# later provide only bacio::bacio. The utilities always call bacio
# with default (4-byte) integers. (The bacio v2.4.1 release reports
# version 2.4.0 in its CMake package configuration.)
find_package(bacio 2.4.0 REQUIRED)
if(TARGET bacio::bacio)
  set(BACIO_LIB bacio::bacio)
else()
  set(BACIO_LIB bacio::bacio_4)
endif()

# w3emc: w3emc >= 2.10.0 contains everything that used to be in
# w3nco. With an older w3emc, w3nco is required as well.
find_package(w3emc 2.7.3 REQUIRED)
if(w3emc_VERSION VERSION_LESS 2.10.0)
  find_package(w3nco 2.4.1 REQUIRED)
  foreach(kind 4 8 d)
    set(W3_LIBS_${kind} w3emc::w3emc_${kind} w3nco::w3nco_${kind})
  endforeach()
else()
  foreach(kind 4 8 d)
    set(W3_LIBS_${kind} w3emc::w3emc_${kind})
  endforeach()
endif()
foreach(kind 4 8 d)
  if(NOT TARGET w3emc::w3emc_${kind})
    message(FATAL_ERROR "util_shared needs the _4, _8 and _d builds of w3emc, "
      "but target w3emc::w3emc_${kind} was not found. Build w3emc with "
      "-DBUILD_4=ON -DBUILD_D=ON -DBUILD_8=ON (spack: w3emc precision=4,d,8).")
  endif()
endforeach()

# ip (and sp for ip < 5.0.0) for anomgb.
if(BUILD_ANOMGB)
  find_package(ip 3.3.3 REQUIRED)
  if(ip_VERSION VERSION_LESS 5.0.0)
    find_package(sp 2.3.3 REQUIRED)
  endif()
endif()

# bufr for cwordsh and debufr. bufr 11.x may provide bufr_4 (static
# arrays), bufr_4_DA (dynamic allocation) or both; the WCOSS2 build
# used bufr_4 for cwordsh and bufr_4_DA for debufr. From bufr 11.5 on
# there is only bufr_4, which always allocates dynamically.
if(BUILD_BUFR_UTILS)
  find_package(bufr 11.4.0 REQUIRED)
  if(TARGET bufr::bufr_4)
    set(BUFR_LIB_4 bufr::bufr_4)
  else()
    set(BUFR_LIB_4 bufr::bufr_4_DA)
  endif()
  if(TARGET bufr::bufr_4_DA)
    set(BUFR_LIB_4_DA bufr::bufr_4_DA)
  else()
    set(BUFR_LIB_4_DA bufr::bufr_4)
  endif()
endif()

# Build the utilities.
add_subdirectory(sorc)

# Install the scripts and data files in the same layout as the
# operational installation ($HOMEshared/{bin,ush,fix,parm}).
if(INSTALL_SCRIPTS)
  install(DIRECTORY ush/ DESTINATION ush USE_SOURCE_PERMISSIONS)
  install(DIRECTORY fix/ DESTINATION fix USE_SOURCE_PERMISSIONS)
  install(DIRECTORY parm/ DESTINATION parm USE_SOURCE_PERMISSIONS)
endif()

# Generate and install an Lmod modulefile equivalent to
# the operational WCOSS2 util_shared/1.4.0 modulefile, pointing at this
# installation.
configure_file(cmake/util_shared.lua.in ${CMAKE_BINARY_DIR}/modulefiles/${PROJECT_VERSION}.lua @ONLY)
install(FILES ${CMAKE_BINARY_DIR}/modulefiles/${PROJECT_VERSION}.lua
  DESTINATION ${CMAKE_INSTALL_DATADIR}/modulefiles/${PROJECT_NAME})

# Turn on unit testing.
include(CTest)
if(BUILD_TESTING)
  add_subdirectory(tests)
endif()
