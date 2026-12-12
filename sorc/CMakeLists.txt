# This is the CMake file for the sorc directory of NCEPLIBS-util_shared.
#
# Each utility keeps its sources in its own <name>.fd (Fortran) or
# <name>.cd (C) directory. The flags and libraries match those used
# for the WCOSS2 build of util_shared 1.4.0:
#
#   utility        flags            libraries (WCOSS2 build)
#   anomgb         -r8              w3nco_d ip_d sp_d bacio_4
#   ascii2shp      (C)              shapelib (bundled)
#   bull2seq       -i8 -r8          w3nco_8
#   bullproi       -i8 -r8          w3nco_8
#   cwordsh                         w3nco_4 bufr_4
#   debufr         (C + Fortran)    bufr_4_DA
#   mk125fls       -i8 -r8          w3nco_8
#   mk125flw       -i8 -r8          w3nco_8
#   mkgrb25        -i8 -r8          w3nco_8 w3emc_8
#   overdate.grib                   w3nco_4 bacio_4
#   overgridid                      w3nco_4 bacio_4
#   supvit         -r8              w3emc_d w3nco_d
#   ukauxfld       -i8 -r8          w3nco_8 bacio_8
#   unpmgrb1       -i8 -r8          w3nco_8
#   webtitle                        w3nco_4

if(BUILD_ANOMGB)
  add_subdirectory(anomgb.fd)
endif()
if(BUILD_ASCII2SHP)
  add_subdirectory(ascii2shp.cd)
endif()
add_subdirectory(bull2seq.fd)
add_subdirectory(bullproi.fd)
if(BUILD_BUFR_UTILS)
  if(bufr_VERSION VERSION_GREATER_EQUAL 12.0.0)
    add_subdirectory(bufr12_compat)
  endif()
  add_subdirectory(cwordsh.fd)
  add_subdirectory(debufr.fd)
endif()
add_subdirectory(mk125fls.fd)
add_subdirectory(mk125flw.fd)
add_subdirectory(mkgrb25.fd)
add_subdirectory(overdate.grib.fd)
add_subdirectory(overgridid.fd)
add_subdirectory(supvit.fd)
add_subdirectory(ukauxfld.fd)
add_subdirectory(unpmgrb1.fd)
add_subdirectory(webtitle.fd)
