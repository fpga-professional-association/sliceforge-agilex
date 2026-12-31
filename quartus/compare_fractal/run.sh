#!/bin/bash
# Fits run one at a time: each needs over 4 GB.
B=/c/altera_pro/26.1/quartus/bin64
$B/quartus_syn compare > syn.log 2>&1 || { echo syn failed; grep ^Error syn.log; exit 1; }
for s in 1 2 3; do
 $B/quartus_fit compare --seed=$s > fit_$s.log 2>&1 || { echo "fit $s failed"; exit 1; }
 echo "== seed $s"; python -X utf8 ../entity_alms.py output_files/compare.fit.place.rpt '\|g\.m\|' | tee ../../results/alms_fractal_seed$s.txt
 $B/quartus_sta -t corners.tcl compare > ../../results/sta_fractal_seed$s.txt 2>&1; grep CORNER ../../results/sta_fractal_seed$s.txt | grep setup
done
