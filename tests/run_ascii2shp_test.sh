#!/bin/bash
# Test ascii2shp: convert three points in "generate" format to a
# point shapefile.
# Usage: run_ascii2shp_test.sh <ascii2shp>
set -eux
ascii2shp=$1
rm -rf ascii2shp_test && mkdir ascii2shp_test && cd ascii2shp_test

cat > points.txt <<EOT
1 -77.0 38.9
2 -76.5 39.3
3 -75.2 40.0
END
EOT
$ascii2shp points points < points.txt
ls -l points.shp points.shx points.dbf
# Main file: 100-byte header + 3 x (8-byte record header + 20-byte point).
[ "$(wc -c < points.shp | tr -d " ")" = 184 ]
# Index file: 100-byte header + 3 x 8 bytes.
[ "$(wc -c < points.shx | tr -d " ")" = 124 ]
echo "SUCCESS"
