#!/bin/sh
# Tutorial 1: absorption spectrum of pyrene from the ground state.
# Usage: run.sh BINDIR [NPROC]   (BINDIR: where the three programs are)
set -e
B=${1:?usage: run.sh BINDIR [NPROC]}; NP=${2:-4}
for f in phi3file phi4file dmu2file; do [ -f $f ] || xz -dk $f.xz; done
# a phase that fails: the programs write the reason in their log, show its last lines
fail() { echo "$1 failed, see $2:" >&2; grep -v '^[[:space:]]*$' "$2" | tail -n 5 | sed 's/^/  /' >&2; exit 1; }
# each program overwrites out.oct (the options it used): keep one copy per phase
$B/thermal_anharmonicity_fase1 > fase1.log || fail "phase 1" fase1.log; cp out.oct out.fase1.oct
$B/thermal_anharmonicity_fase2a > fase2a.log || fail "phase 2a" fase2a.log; cp out.oct out.fase2a.oct
mpirun -np $NP $B/thermal_anharmonicity_fase2b > fase2b.log || fail "phase 2b" fase2b.log; cp out.oct out.fase2b.oct
echo "done: see resonanceslist, dunhamparams, bandlist and hist_abs_*"
# strongest lines and figure (needs numpy; matplotlib for the figure)
python3 "$(dirname "$0")/plot_spectrum.py" . 8 || echo "plot_spectrum.py failed (numpy/matplotlib missing?)"
