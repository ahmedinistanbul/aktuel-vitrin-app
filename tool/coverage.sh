#!/bin/sh
# Line coverage over hand-written code only: generated l10n and *.g.dart are skipped.
awk -F: '
  /^SF:/ { sf=$2; skip = (sf ~ /lib\/l10n\// || sf ~ /\.g\.dart$/) }
  /^LF:/ { if (!skip) lf+=$2 }
  /^LH:/ { if (!skip) lh+=$2 }
  END { if (lf==0) { print "0.0"; exit } printf "%.1f\n", 100*lh/lf }
' coverage/lcov.info
