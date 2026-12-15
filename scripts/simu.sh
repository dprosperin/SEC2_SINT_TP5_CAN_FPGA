#!/usr/bin/env bash
# simu.sh - Simulation GHDL puis ouverture de GTKWave
#
# Usage : scripts/simu.sh [testbench] [stop_time] [instance]
#   testbench : entité de test (défaut : test_bench)
#   stop_time : durée simulée, ex. 1us, 500ns, 10ms (défaut : 1us)
#   instance  : instance dont les signaux sont affichés (défaut : mainMap)
#
# Compile src/*.vhd puis sim/*.vhd dans build/, lance la simulation
# et ouvre build/<testbench>.ghw dans GTKWave.
#
# Affichage dans GTKWave :
#   - si sim/<testbench>.gtkw existe (File > Write Save File dans GTKWave),
#     cette disposition est rechargée telle quelle ;
#   - sinon, tous les signaux de l'instance <instance> sont ajoutés
#     automatiquement, puis zoom sur toute la simulation.

set -euo pipefail

TB="${1:-test_bench}"
STOP="${2:-1us}"
INST="${3:-mainMap}"
STD="08"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT/build"
WAVE="$BUILD/$TB.ghw"
GHDL_OPTS=(--std="$STD" -fsynopsys)

mkdir -p "$BUILD"
# On travaille dans build/ : les fichiers générés par GHDL (work-obj*.cf,
# exécutable selon le backend) restent hors des sources.
cd "$BUILD"

shopt -s nullglob
SRCS=("$ROOT"/src/*.vhd "$ROOT"/sim/*.vhd)
if [ ${#SRCS[@]} -eq 0 ]; then
    echo "Aucun fichier .vhd dans src/ ou sim/" >&2
    exit 1
fi

echo "==> Analyse (${#SRCS[@]} fichiers, VHDL-20$STD)"
ghdl -i "${GHDL_OPTS[@]}" "${SRCS[@]}"

echo "==> Élaboration de $TB"
ghdl -m "${GHDL_OPTS[@]}" "$TB"

echo "==> Simulation jusqu'à $STOP"
ghdl -r "${GHDL_OPTS[@]}" "$TB" --stop-time="$STOP" --wave="$WAVE"

echo "==> Ouverture de $WAVE dans GTKWave"
if ! command -v gtkwave >/dev/null 2>&1; then
    echo "gtkwave introuvable : installe-le ou ouvre $WAVE à la main." >&2
    exit 0
fi

SAVE="$ROOT/sim/$TB.gtkw"
if [ -f "$SAVE" ]; then
    echo "    disposition : $SAVE"
    GTKWAVE_ARGS=("$WAVE" "$SAVE")
else
    # Script Tcl : ajoute les signaux de l'instance $INST (GHDL met les noms
    # en minuscules, d'où la comparaison insensible à la casse). Les vecteurs
    # apparaissent bit par bit (x[0], x[1]...) : on n'en garde qu'un par
    # vecteur, GTKWave affiche alors le vecteur complet.
    TCL="$BUILD/$TB.tcl"
    cat > "$TCL" <<TCLEOF
set pattern "*.${INST}.*"
set sigs {}
set seen [dict create]
for {set i 0} {\$i < [gtkwave::getNumFacs]} {incr i} {
    set name [gtkwave::getFacName \$i]
    if {![string match -nocase \$pattern \$name]} { continue }
    regsub {\\[[0-9]+\\]\$} \$name {} base
    if {[dict exists \$seen \$base]} { continue }
    dict set seen \$base 1
    lappend sigs \$name
}
if {[llength \$sigs] == 0} {
    puts "Aucun signal trouvé pour l'instance ${INST}"
} else {
    gtkwave::addSignalsFromList \$sigs
}
gtkwave::/Time/Zoom/Zoom_Full
TCLEOF
    echo "    signaux de l'instance : $INST"
    GTKWAVE_ARGS=(-S "$TCL" "$WAVE")
fi

# Détaché du terminal de la tâche VS Code pour que GTKWave reste ouvert
setsid -f gtkwave "${GTKWAVE_ARGS[@]}" >/dev/null 2>&1
