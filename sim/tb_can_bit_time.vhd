-- Exemple de testbench pour la base de temps.
-- BIT_CYCLES=8 reduit la duree des essais (1 bit = 80 ns).
library ieee;
use ieee.std_logic_1164.all;

entity tb_CanBitTime is
end entity;

architecture sim of tb_CanBitTime is
  signal clock      : std_logic := '0';
  signal reset      : std_logic := '1';
  signal bit_tick   : std_logic;
  signal bit_sample : std_logic;
begin
  clock <= not clock after 5 ns;

  dut: entity work.CanBitTime
    generic map (BIT_CYCLES => 800)
    port map (
      clock => clock, reset => reset,
      bit_tick => bit_tick, bit_sample => bit_sample
    );

  process
  begin
    wait for 20 ns;
    reset <= '0';
    wait for 3000 ns;
    assert false report "Fin de la simulation de BaseTemps" severity note;
    wait;
  end process;
end architecture;
