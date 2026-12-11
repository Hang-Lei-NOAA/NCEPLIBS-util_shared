#!/bin/sh

######################################################################
#
# Build executable utility: util_shared using module compile standard
#
######################################################################

module load intel/19.1.3.304
module load PrgEnv-intel/8.1.0
module load craype/2.7.8
module load cray-mpich/8.1.7
module load prod_util/2.0.8
module load prod_envir/2.0.4
machine=$(getsystem -s)
ver=1.4.0

if [ "$machine" = "Cray" ] || [ "$machine" = "Dell" ] ; then
   echo " "
   echo " You are on WCOSS:  $(getsystem -s)"
elif [ "$machine" = "Cactus" ] || [ "$machine" = "Dogwood" ] ; then
   echo " "
   echo " You are on WCOSS2:  $(getsystem -s)"
   machine=wcoss2
else
   echo " "
   echo " Your machine is $machine is not recognized as a WCOSS machine."
   echo " The script $0 can not continue.  Aborting!"
   echo " "
   exit
fi
echo " "

machine_lc=${machine,,} # Get lower case

# Load required modules
module use ../modulefiles
module load build_util_shared/$machine_lc/$ver
module list

dirlist="anomgb ascii2shp bull2seq bullproi cwordsh debufr mk125fls mk125flw mkgrb25 overgridid overdate.grib supvit ukauxfld unpmgrb1 webtitle "

set -x

for dir in $dirlist
do
  if [ $dir = ascii2shp ] ; then
     cd $dir.cd
  else
     cd $dir.fd
  fi
  set +x
  echo " "
  echo " ### ${dir} ### "
  echo " "
  set -x
  mkdir -p ../../bin
  make
  mv ${dir} ../../bin
  make clean
  set +x
  echo " "
  echo " ######################################### "
  echo " "
  cd ..
done
