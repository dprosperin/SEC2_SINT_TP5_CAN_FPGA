# TP5 : SINT CAN FPGA

## Compilation testbench


<!-- ```bash
rm -rf sim/build
mkdir -p sim/build
ghdl -a --std=08 --workdir=sim/build src/blink.vhd sim/testbench_blink.vhd
ghdl -e --std=08 --workdir=sim/build -o sim/build/testbench_blink testbench_blink
./sim/build/testbench_blink --read-wave-opt=sim/wave.opt --fst=sim/build/sim.fst --stop-time=1100ms
``` -->


```bash
    cmod +x ./sim/vivado_sim.sh
    ./vivado
```

## 3.2 Simulation du diviseur d'horloge

### 1- Horloge avec une période de 10ns 

La solution permettant de générer une horloge avec une période de 10ns consiste à définir un process qui change d'état toute les 5 ns. 

Voici un extrait du testbench_div.vhd :
```vhdl
clk_10ns : process
    begin
        clk <= '1';
        wait for 5 ns;
        clk <= '0';
        wait for 5 ns;
    end process; 
```

Voici une capture d'écran de gtkwave, on peut voir avec les markeurs que la prériode du signal `clk_in` est bien de 10ns.

![alt text](images/question3.2_clk_10ns.png)

### 2- Observez `clk_out` avec une valeur de div paire.

![alt text](images/question3.2_div_4.png)

#### 3- Observez `clk_out` avec une valeur de div impaire.

![alt text](images/question3.2_div_3.png)

Le composant `clock_div` est un diviseur de fréquence. Il divise l'horloge `clk_in` par `div`.
Lorque `div` est paire, le rapport cyclique est systématiquement de 50%.
Si `div` est impaire, le rapport cyclique vaut (div / 2) / div.
Pour `div = 3`, le rapport cyclique est donc de (3 / 2) / 3 soit 1/3.