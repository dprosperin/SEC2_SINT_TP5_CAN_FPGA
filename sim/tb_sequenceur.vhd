library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_Sequenceur is
end entity;

architecture sim of tb_Sequenceur is
  signal clock_tb        : std_logic := '0';
  signal reset_tb        : std_logic := '1';
  signal start_tb        : std_logic := '0';
  signal dlc_tb          : unsigned(7 downto 0)  := (others => '0');
  signal dataIn_tb       : unsigned(63 downto 0) := (others => '0');
  signal bit_tick_tb     : std_logic;
  signal bit_sample_tb   : std_logic;
  signal inReady_tb      : std_logic := '1';
  signal logicalBit_tb   : std_logic;
  signal logicalValid_tb : std_logic;
  signal stuffEnable_tb  : std_logic;
begin
  clock_tb <= not clock_tb after 5 ns;

  base_temps: entity work.CanBitTime
    generic map (
      BIT_CYCLES => 800
    )
    port map (
      clock      => clock_tb,
      reset      => reset_tb,
      bit_tick   => bit_tick_tb,
      bit_sample => bit_sample_tb
    );

  mainMap: entity work.Sequenceur
    port map (
      clock        => clock_tb,
      reset        => reset_tb,
      start        => start_tb,
      dlc          => dlc_tb,
      dataIn       => dataIn_tb,
      bit_tick     => bit_tick_tb,
      inReady      => inReady_tb,
      logicalBit   => logicalBit_tb,
      logicalValid => logicalValid_tb,
      stuffEnable  => stuffEnable_tb
    );

  process
  begin

    -- Trame 1
    -- SOF ID            RTR IDE r0 DLC    DATA         CRC_SEQ            CRC_DEL    ACK  EOF       Intermission
    --  0  000'0001'0100  0   0   0  0001    0000'0001   111'0111'0101'0011    1      11   1111111   111

    -- Reset pendant 100 ns
    wait for 100 ns;
    reset_tb <= '0';
    inReady_tb <= '1';

    -- Trame de référence : DLC = 1, donnée 0x01
    dlc_tb    <= to_unsigned(1, 8);
    dataIn_tb <= x"0000000000000001";

    -- Impulsion start d'un cycle d'horloge
    wait until rising_edge(clock_tb);
    start_tb <= '1';
    wait until rising_edge(clock_tb);
    start_tb <= '0';

    -- Cas dlc = 0
    -- Pas de DATA produite, on passe directement aux CRC
    -- SOF ID            RTR IDE r0 DLC    DATA  CRC_SEQ            CRC_DEL    ACK  EOF       Intermission
    --  0  000'0001'0100  0   0   0  0001    X   111'0111'0101'0011    1      11   1111111   111
    wait for 500 us;
    reset_tb <= '0';
    inReady_tb <= '1';

    -- Trame de référence : DLC = 0, donnée 0
    dlc_tb    <= to_unsigned(0, 8);
    dataIn_tb <= (others => '0');

    -- Impulsion start d'un cycle d'horloge
    wait until rising_edge(clock_tb);
    start_tb <= '1';
    wait until rising_edge(clock_tb);
    start_tb <= '0';

    -- Cas dlc > 8
    -- Start ignoré
    wait for 500 us;
    reset_tb <= '0';
    inReady_tb <= '1';

    -- Trame de référence : DLC = 9, donnée 0
    dlc_tb    <= to_unsigned(9, 8);
    dataIn_tb <= (others => '0');

    -- Impulsion start d'un cycle d'horloge
    wait until rising_edge(clock_tb);
    start_tb <= '1';
    wait until rising_edge(clock_tb);
    start_tb <= '0';


    -- Cas dlc = 2
    -- SOF ID            RTR IDE r0 DLC    DATA                  CRC_SEQ            CRC_DEL    ACK  EOF       Intermission
    --  0  000'0001'0100  0   0   0  0010  1010'0101'0011'1100   111'0111'0101'0011    1      11   1111111   111
    wait for 500 us;
    reset_tb <= '0';
    inReady_tb <= '1';

    -- Trame de référence : DLC = 2, donnée 0xA53C
    dlc_tb    <= to_unsigned(2, 8);
    dataIn_tb <= 64x"A53C";

    -- Impulsion start d'un cycle d'horloge
    wait until rising_edge(clock_tb);
    start_tb <= '1';
    wait until rising_edge(clock_tb);
    start_tb <= '0';

    -- Modification de dataIn après le start
    -- SOF ID            RTR IDE r0 DLC    DATA                  CRC_SEQ            CRC_DEL    ACK  EOF       Intermission
    --  0  000'0001'0100  0   0   0  0010  1010'0101'0011'1100   111'0111'0101'0011    1      11   1111111   111
    wait for 500 us;
    reset_tb <= '0';
    inReady_tb <= '1';

    -- Trame de référence : DLC = 2, donnée 0xA53C
    dlc_tb    <= to_unsigned(2, 8);
    dataIn_tb <= 64x"A53C";


    -- Impulsion start d'un cycle d'horloge
    wait until rising_edge(clock_tb);
    start_tb <= '1';
    wait until rising_edge(clock_tb);
    start_tb <= '0';

    wait for 200 us;
    dataIn_tb <= 64x"A53D";


    wait for 14 us;
    assert false report "Fin de la simulation du Sequenceur" severity note;
    wait;
  end process;
end architecture;