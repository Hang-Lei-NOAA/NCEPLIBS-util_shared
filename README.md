# NCEPLIBS-util_shared

NCEP production utilities shared by operational applications (util_shared). 

This is part of the [NCEPLIBS](https://github.com/NOAA-EMC/NCEPLIBS) project.

To submit bug reports, feature requests, or other code-related issues including installation and usage questions, please create a GitHub issue. For general NCEPLIBS inquiries, contact Hang Lei or Alex Richert. For issues and pull requests in other repositories (e.g., ufs-weather-model) requiring NCEPLIBS team attention, please tag '@NOAA-EMC/nceplibs'.

## Contents

| Utility | Environment variable | Libraries used |
|---|---|---|
| anomgb | `$ANOMGB` | w3emc_d, ip_d (sp_d), bacio |
| ascii2shp | `$ASCII2SHP` | bundled shapelib (C) |
| bull2seq | `$BULL2SEQ` | w3emc_8 |
| bullproi | `$BULLPROI` | w3emc_8 |
| cwordsh | `$CWORDSH` | w3emc_4, bufr_4 |
| debufr | `$DEBUFR` | bufr_4 (dynamic allocation) |
| mk125fls | `$MK125FLS` | w3emc_8 |
| mk125flw | `$MK125FLW` | w3emc_8 |
| mkgrb25 | `$MKGRB25` | w3emc_8 |
| overdate.grib | `$OVERDATEGRIB` | w3emc_4, bacio |
| overgridid | `$OVERGRIDID` | w3emc_4, bacio |
| supvit | `$SUPVIT` | w3emc_d |
| ukauxfld | `$UKAUXFLD` | w3emc_8, bacio |
| unpmgrb1 | `$UNPMGRB1` | w3emc_8 |
| webtitle | `$WEBTITLE` | w3emc_4 |

The `ush`, `fix` and `parm` directories are installed alongside `bin`
and are found through `$USHshared`, `$FIXshared` and `$PARMshared`.

## Prerequisites

- [NCEPLIBS-bacio](https://github.com/NOAA-EMC/NCEPLIBS-bacio) 2.4.1 or later.
- [NCEPLIBS-w3emc](https://github.com/NOAA-EMC/NCEPLIBS-w3emc) built with
  its `_4`, `_d` and `_8` libraries (`-DBUILD_8=ON`). w3emc 2.10.0 and
  later include the former w3nco routines; with an older w3emc,
  [NCEPLIBS-w3nco](https://github.com/NOAA-EMC/NCEPLIBS-w3nco) is also
  required.
- [NCEPLIBS-ip](https://github.com/NOAA-EMC/NCEPLIBS-ip) 3.3.3 or later
  (for anomgb). With ip earlier than 5.0.0,
  [NCEPLIBS-sp](https://github.com/NOAA-EMC/NCEPLIBS-sp) is also required.
- [NCEPLIBS-bufr](https://github.com/NOAA-EMC/NCEPLIBS-bufr) 11.4.0 or
  later (for cwordsh and debufr).
- CMake 3.18 or later, and C and Fortran compilers (Intel, GNU or NVHPC).

The WCOSS2 build of util_shared 1.4.0 used bacio 2.4.1, w3emc 2.7.3,
w3nco 2.4.1, ip 3.3.3, sp 2.3.3 and bufr 11.4.0. On WCOSS2, load those
library modules before running CMake.

## Building with CMake

```
mkdir build && cd build
cmake -DCMAKE_INSTALL_PREFIX=/path/to/install \
      -DCMAKE_PREFIX_PATH="/path/to/bacio;/path/to/w3emc;/path/to/ip;/path/to/bufr" ..
make -j4
ctest
make install
```

CMake options:

| Option | Default | Description |
|---|---|---|
| `BUILD_ANOMGB` | ON | Build anomgb (requires ip) |
| `BUILD_ASCII2SHP` | ON | Build ascii2shp |
| `BUILD_BUFR_UTILS` | ON | Build cwordsh and debufr (requires bufr) |
| `INSTALL_SCRIPTS` | ON | Install the ush scripts and the fix and parm files |
| `BUILD_TESTING` | ON | Build the tests |

The installation has the same layout as the operational one: `bin/`,
`ush/`, `fix/` and `parm/`. An Lmod modulefile that sets the same
variables as the operational WCOSS2 `util_shared/1.4.0` modulefile is
installed as
`share/modulefiles/util_shared/<version>.lua`:

```
module use /path/to/install/share/modulefiles
module load util_shared
```

## Building with Spack

The Spack recipe is in [spack/package.py](spack/package.py) (package
name `util-shared`); see [spack/README](spack/README). Loading the
package sets the same environment variables as the modulefile.

```
spack install util-shared
spack load util-shared
```

## Disclaimer

The United States Department of Commerce (DOC) GitHub project code is
provided on an "as is" basis and the user assumes responsibility for its
use. See [DISCLAIMER](DISCLAIMER).

## License

This project is part of the NOAA-EMC ecosystem. See [LICENSE](LICENSE)
and [DISCLAIMER](DISCLAIMER) for details.
