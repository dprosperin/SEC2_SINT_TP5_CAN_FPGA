library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_OctetTx is
end entity;

architecture sim of tb_OctetTx is
  signal clock_tb    : std_logic := '0';
  signal reset_tb    : std_logic := '1';
  signal start_tb    : std_logic;
  signal dataIn_tb   : unsigned((8) - 1 downto 0);
  signal bit_tick_tb : std_logic;
  signal tx_tb       : std_logic;
  signal busy_tb     : std_logic;
begin
  clock_tb <= not clock_tb after 5 ns;

  base_temps: entity work.CanBitTime
    generic map (
      BIT_CYCLES => 800
    )
    port map (
      clock      => clock_tb,
      reset      => reset_tb,
      bit_tick   => bit_tick_tb,   -- sortie qui pilote bit_tick_tb
      bit_sample => open           -- pas utilisée ici
    );

  dut: entity work.OctetTx
    port map (
      clock => clock_tb, reset => reset_tb,
      bit_tick => bit_tick_tb, start => start_tb,
      dataIn => dataIn_tb, tx => tx_tb,
      busy => busy_tb
    );

  process
  begin
    -- Test 1
    -- pas de reset 
    -- on démarre à 10 us
    -- dataIn à 0xA5 en continue
    -- impulsion start de 1 us
    wait for 10 us;
    reset_tb <= '0';
    dataIn_tb <= x"A5";

    start_tb  <= '1';
    wait for 1 us;
    start_tb  <= '0';

    -- Test 2
    -- pas de reset 
    -- on démarre à 10 us
    -- dataIn à 0x00 en continue
    -- impulsion start de 1 us
    wait for 74 us;
    reset_tb <= '0';
    dataIn_tb <= x"00";

    start_tb  <= '1';
    wait for 1 us;
    start_tb  <= '0';

    -- Test 3
    -- pas de reset 
    -- dataIn à 0xA5 puis 0xAA au bout de 25 us
    -- impulsion start de 1 us
    wait for 74 us;
    reset_tb <= '0';
    dataIn_tb <= x"A5";

    start_tb  <= '1';
    wait for 1 us;
    start_tb  <= '0';

    wait for 25 us;
    dataIn_tb <= x"AA";

    -- Test 4
    -- pas de reset 
    -- dataIn à 0xA5 puis 0xAA au bout de 25 us
    -- impulsion start de 1 us et deuxième impulsion start à 25 us
    wait for 74 us;
    reset_tb <= '0';
    dataIn_tb <= x"A5";

    start_tb  <= '1';
    wait for 1 us;
    start_tb  <= '0';

    wait for 25 us;
    dataIn_tb <= x"AA";

    start_tb  <= '1';
    wait for 1 us;
    start_tb  <= '0';

    -- Test 5
    -- reset = 1
    -- on démarre à 10 us
    -- dataIn à 0xA5 en continue
    -- impulsion start de 1 us
    wait for 74 us;
    reset_tb <= '1';
    dataIn_tb <= x"A5";

    start_tb  <= '1';
    wait for 1 us;
    start_tb  <= '0';

    wait for 400 us;
    assert false report "Fin de la simulation de BaseTemps" severity note;
    wait;
  end process;
end architecture;