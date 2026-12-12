#!/bin/bash
# Test debufr and cwordsh on a small BUFR file written by make_bufr.
# Usage: run_bufr_utils_test.sh <make_bufr> <dx table> <debufr> <cwordsh>
set -eux
make_bufr=$1
dxtable=$2
debufr=$3
cwordsh=$4
rm -rf bufr_utils_test && mkdir bufr_utils_test && cd bufr_utils_test

$make_bufr $dxtable test.bufr
ls -l test.bufr

# debufr: version, help, then decode the file.
$debufr -v | tee debufr_v.out
grep -q "BUFRLIB" debufr_v.out
$debufr -h > debufr_h.out
grep -q "USAGE" debufr_h.out
$debufr -o test.debufr.out test.bufr
grep -q "NC000001" test.debufr.out
grep -q "2024" test.debufr.out
grep -q "273.00" test.debufr.out

# cwordsh: block the file, unblock it again, and compare.
printf 'block\ntest.bufr\ntest.blocked\n' | $cwordsh
printf 'unblk\ntest.blocked\ntest.unblocked\n' | $cwordsh
ls -l test.bufr test.blocked test.unblocked
[ "$(wc -c < test.blocked | tr -d " ")" -gt "$(wc -c < test.bufr | tr -d " ")" ]
cmp test.bufr test.unblocked

# cwordsh with an invalid action must fail.
if echo "bogus" | $cwordsh > cwordsh_bad.out 2>&1; then
  echo "cwordsh should fail for an invalid action"; exit 1
fi
echo "SUCCESS"
