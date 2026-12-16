#!/bin/bash
set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <design> [durée] [signal]"
    echo "Ex:    $0 blink.vhd 1100ms led0_tb"
    exit 1
fi

NAME="$(basename "$1" .vhd)"      # blink.vhd -> blink
TB="testbench_${NAME}"            # testbench_blink
TIME="${2:-1100ms}"               # durée (défaut 1100ms)
SIGNAL="${3:-led0_tb}"            # signal (défaut led0_tb, '*' pour tout)

cd "$(dirname "$0")"
rm -rf build
mkdir -p build
cd build

if [ "$SIGNAL" = "*" ]; then
    LOG_PATH="*"
else
    LOG_PATH="/${TB}/${SIGNAL}"
fi

cat > run.tcl <<EOF
open_vcd ${NAME}.vcd
log_vcd ${LOG_PATH}
run ${TIME}
close_vcd
exit
EOF

xvhdl --2008 ../../src/${NAME}.vhd ../${TB}.vhd
xelab ${TB} -s sim_${NAME} -debug typical
xsim sim_${NAME} -tclbatch run.tcl

echo "Résultat : sim/build/${NAME}.vcd"