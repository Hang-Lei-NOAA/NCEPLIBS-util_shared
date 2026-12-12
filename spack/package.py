# Copyright Spack Project Developers. See COPYRIGHT file for details.
#
# SPDX-License-Identifier: (Apache-2.0 OR MIT)

from spack_repo.builtin.build_systems.cmake import CMakePackage

from spack.package import *


class UtilShared(CMakePackage):
    """NCEP production utilities (util_shared): anomgb, ascii2shp,
    bull2seq, bullproi, cwordsh, debufr, mk125fls, mk125flw, mkgrb25,
    overdate.grib, overgridid, supvit, ukauxfld, unpmgrb1 and webtitle,
    plus the ush scripts and fix/parm files used with them.

    This is part of the NCEPLIBS project."""

    homepage = "https://github.com/Hang-Lei-NOAA/NCEPLIBS-util_shared"
    git = "https://github.com/Hang-Lei-NOAA/NCEPLIBS-util_shared"

    maintainers("AlexanderRichert-NOAA", "Hang-Lei-NOAA", "edwardhartnett")

    license("Apache-2.0")

    version("develop", branch="develop")

    variant("anomgb", default=True, description="Build anomgb (requires ip)")
    variant("ascii2shp", default=True, description="Build ascii2shp")
    variant("bufr", default=True, description="Build cwordsh and debufr (requires bufr)")

    depends_on("c", type="build")
    depends_on("fortran", type="build")
    depends_on("cmake@3.18:", type="build")

    depends_on("bacio@2.4.1:")
    # w3emc 2.10.0 and later include the former w3nco routines. The
    # utilities use the _4, _d and _8 builds.
    depends_on("w3emc@2.10: precision=4,d,8")

    with when("+anomgb"):
        depends_on("ip@3.3.3:")
        requires("^ip precision=d", when="^ip@4.1:")
        # ip 5.0.0 and later include the former sp routines.
        depends_on("sp", when="^ip@:4")
        requires("^sp precision=d", when="^sp@2.4:")

    depends_on("bufr@11.4:", when="+bufr")

    def cmake_args(self):
        args = [
            self.define_from_variant("BUILD_ANOMGB", "anomgb"),
            self.define_from_variant("BUILD_ASCII2SHP", "ascii2shp"),
            self.define_from_variant("BUILD_BUFR_UTILS", "bufr"),
            self.define("INSTALL_SCRIPTS", True),
            self.define("BUILD_TESTING", self.run_tests),
        ]
        return args

    def setup_run_environment(self, env: EnvironmentModifications) -> None:
        # Same variables as the operational WCOSS2 util_shared/1.4.0 modulefile.
        prefix = self.prefix
        env.set("UTILSHAREDROOT", prefix)
        env.set("USHshared", prefix.ush)
        env.set("FIXshared", prefix.fix)
        env.set("PARMshared", prefix.parm)
        env.prepend_path("PATH", prefix.ush)

        executables = {
            "ANOMGB": "anomgb",
            "BULL2SEQ": "bull2seq",
            "BULLPROI": "bullproi",
            "SUPVIT": "supvit",
            "MKGRB25": "mkgrb25",
            "ASCII2SHP": "ascii2shp",
            "OVERGRIDID": "overgridid",
            "OVERDATEGRIB": "overdate.grib",
            "DEBUFR": "debufr",
            "CWORDSH": "cwordsh",
            "UKAUXFLD": "ukauxfld",
            "UNPMGRB1": "unpmgrb1",
            "MK125FLS": "mk125fls",
            "MK125FLW": "mk125flw",
            "WEBTITLE": "webtitle",
        }
        skipped = set()
        if self.spec.satisfies("~anomgb"):
            skipped.add("anomgb")
        if self.spec.satisfies("~ascii2shp"):
            skipped.add("ascii2shp")
        if self.spec.satisfies("~bufr"):
            skipped.update(["cwordsh", "debufr"])
        for var, exe in executables.items():
            if exe not in skipped:
                env.set(var, join_path(prefix.bin, exe))

    def check(self):
        with working_dir(self.build_directory):
            ctest("--output-on-failure")
