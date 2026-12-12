#!/bin/bash
# Test overdate.grib: change the GRIB1 reference date to 2025070106.
# Usage: run_overdate_grib_test.sh <make_grib1> <overdate.grib>
set -eux
make_grib1=$1
overdate=$2
rm -rf overdate_grib_test && mkdir overdate_grib_test && cd overdate_grib_test

$make_grib1 fort.11
echo 2025070106 | $overdate

# PDS octets 13-16 (year of century, month, day, hour) and 25 (century).
pds_date() { echo $(od -An -tu1 -j20 -N4 $1) $(od -An -tu1 -j32 -N1 $1); }
[ "$(pds_date fort.11)" = "24 3 15 12 21" ]
[ "$(pds_date fort.51)" = "25 7 1 6 21" ]
[ "$(wc -c < fort.11 | tr -d " ")" = "$(wc -c < fort.51 | tr -d " ")" ]
echo "SUCCESS"
