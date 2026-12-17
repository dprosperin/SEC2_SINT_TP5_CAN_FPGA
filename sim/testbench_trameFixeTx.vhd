library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_TrameFixeTx is
end entity;

architecture sim of tb_TrameFixeTx is
  signal clock_tb    : std_logic := '0';
  signal reset_tb    : std_logic := '1';
  signal start_tb    : std_logic;
  signal bit_tick_tb : std_logic;
  signal bit_sample_tb : std_logic;
  signal cantx_tb    : std_logic;
  signal busy_tb     : std_logic;
begin
  clock_tb <= not clock_tb after 5 ns;

  base_temps: entity work.CanBitTime
    port map (
      clock      => clock_tb,
      reset      => reset_tb,
      bit_tick   => bit_tick_tb,   -- sortie qui pilote bit_tick_tb
      bit_sample => bit_sample_tb
    );

  dut: entity work.TrameFixeTx
    port map (
      clock => clock_tb, 
      reset => reset_tb,
      bit_tick => bit_tick_tb, 
      start => start_tb,
      cantx => cantx_tb,
      busy => busy_tb
    );

  process
  begin
    -- Test 1
    -- pas de reset 
    -- on démarre à 10 us
    -- impulsion start de 1 us
    wait for 10 us;
    reset_tb <= '0';

    start_tb <= '1';
    wait for 1 us;
    start_tb <= '0';

    wait for 400 us;
    assert false report "Fin de la simulation de BaseTemps" severity note;
    wait;
  end process;
end architecture;