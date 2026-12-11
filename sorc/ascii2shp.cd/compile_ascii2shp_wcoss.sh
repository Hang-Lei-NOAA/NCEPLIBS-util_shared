#!/bin/sh

######################################################################
#
# Build executable utility: util_shared using module compile standard
#
######################################################################

LMOD_EXACT_MATCH=no
module load ips/18.0.1.163
module load prod_util/1.1.4
machine=$(getsystem.pl -t)
ver=1.4.0

if [ "$machine" = "Cray" ] || [ "$machine" = "Dell" ]; then
   echo " "
   echo " You are on WCOSS:  $(getsystem.pl -p)"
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
module use ../../modulefiles
module load build_util_shared/$machine_lc/$ver
module list

set -x
mkdir -p ../../exec

make
./configure
make
mv ascii2shp ../../exec
make clean
