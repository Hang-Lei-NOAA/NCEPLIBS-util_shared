#!/bin/bash
# Test webtitle: build the web graphics title for a 24-h forecast
# from 2024-03-15 12Z (valid Saturday 2024-03-16 12Z).
# Usage: run_webtitle_test.sh <webtitle>
set -eux
webtitle=$1
rm -rf webtitle_test && mkdir webtitle_test && cd webtitle_test

echo 00242024031512 | $webtitle
cat fort.55
grep -q "^03/15/2024 12UTC 024HR FCST VALID SAT 03/16/2024 12UTC  NCEP/NWS/NOAA" fort.55
echo "SUCCESS"
