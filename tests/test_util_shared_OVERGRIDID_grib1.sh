#!/bin/sh
#            Test Utilities for GRIB1
#    The script tests the following utilities in GRIB1
#    1. Executable OVERGRIDID

set +x

echo " "
echo "###################################################"
echo " Test Utilities for GRIB1"
echo "###################################################"
echo " "

module load intel/19.1.3.304
module load PrgEnv-intel/8.1.0
module load craype/2.7.8
module load cray-mpich/8.1.7
module load prod_util/2.0.8
module load prod_envir/2.0.4

#
#   This is a test version of UTIL_SHARED.v1.3.0 on DELL
#

#module use /gpfs/dell1/nco/ops/nwpara/modulefiles/compiler_prod/ips/18.0.1
module use /usrx/local/nceplibs/dev/NCEPLIBS/modulefiles
module load util_shared/1.3.0

module list

export cyc=00
export cycle=t${cyc}z

#
#  Setup working directories
#
# If you want to use temporary directories,
# you can change variable dir to temporary
#
export data=/gpfs/dell2/stmp/${LOGNAME}/data
export output=/gpfs/dell2/stmp/${LOGNAME}/output
mkdir -p $data $output

#
#  Clean up temp directory before test starts
#
if [ "$(ls -A $output)" ]; then
   echo "Cleaning $output"
   rm $output/*
fi
if [ "$(ls -A $data)" ]; then
   echo "Cleaning $data"
   rm $data/*
fi

cp /usrx/local/nceplibs/dev/lib/gfs_grib1/*  $data
cd $data

set +x
echo " "
echo "##########################################################################"
echo "  Test OVERGRIDID "
echo "  THIS SCRIPT READ A FORECAST FILE (UNIT 11), MODIFIES PDS OCTET(8)"
echo "  TO CORRECT THE GRIB GRID ID AND RE-WRITES THE FILE TO UNIT 51."
echo "  STANDARD INPUT IS A 3-DIGIT INTEGER, FOR EXAMPLE 255 (User define grid)"
echo "##########################################################################"
echo " "

# THIS SCRIPT READ A FORECAST FILE (UNIT 11), MODIFIES PDS OCTET(8)
# TO CORRECT THE GRIB GRID ID AND RE-WRITES THE FILE TO UNIT 51.
# STANDARD INPUT IS A 3-DIGIT INTEGER, FOR EXAMPLE 255 (User define grid)

echo $OVERGRIDID

ln -s gfs.t00z.pgrb.1p00.f012_grib1  fort.11
$OVERGRIDID >> pgmout <<EOF 2>errfile
255
EOF
if [ $? -eq 0 ]; then echo ""; echo " Execute OVERGRIDID :  PASS ! "; echo ""; else echo " Execute OVERGRIDID :  FAIL !" ;echo ""; err=1; fi
sleep 2

mv fort.51 gfs.t00z.pgrb.1p00.f012_grib1_new
rm fort.11

cp gfs.t00z.pgrb.1p00.f012_grib1_new $output
echo " Output files from OVERGRIDID : "
echo " "
ls -l $output
echo " "
