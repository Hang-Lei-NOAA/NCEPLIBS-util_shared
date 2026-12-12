#!/bin/bash
# Test overgridid: change the GRIB1 grid id (PDS octet 7) to 255.
# Usage: run_overgridid_test.sh <make_grib1> <overgridid>
set -eux
make_grib1=$1
overgridid=$2
rm -rf overgridid_test && mkdir overgridid_test && cd overgridid_test

$make_grib1 fort.11
echo 255 | $overgridid

# PDS starts after the 8-byte indicator section; octet 7 is the grid id.
before=$(od -An -tu1 -j14 -N1 fort.11 | tr -d ' ')
after=$(od -An -tu1 -j14 -N1 fort.51 | tr -d ' ')
[ "$before" = 3 ]
[ "$after" = 255 ]
# Nothing else may change.
cmp fort.11 fort.51 15 15
[ "$(wc -c < fort.11 | tr -d " ")" = "$(wc -c < fort.51 | tr -d " ")" ]
echo "SUCCESS"
