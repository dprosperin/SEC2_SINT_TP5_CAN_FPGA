library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_BitStuffer is
end entity;

architecture sim of tb_BitStuffer is
  signal clock_tb       : std_logic := '0';
  signal reset_tb       : std_logic := '1';
  signal bit_tick_tb    : std_logic;
  signal bit_sample_tb  : std_logic;
  signal inBit_tb       : std_logic := '1';
  signal inValid_tb     : std_logic := '0';
  signal stuffEnable_tb : std_logic := '0';
  signal outBit_tb      : std_logic;
  signal inReady_tb     : std_logic;

  -- Signaux de repère, uniquement dans le testbench
  signal debut_mot_tb   : std_logic := '0';  -- impulsion au début de chaque mot
  signal fin_mot_tb     : std_logic := '0';  -- impulsion à la fin de chaque mot
  signal num_test_tb    : natural   := 0;    -- numéro du test en cours
begin
  clock_tb <= not clock_tb after 5 ns;

  base_temps: entity work.CanBitTime
    generic map (
      BIT_CYCLES => 8   -- 1 bit = 80 ns en simulation (800 sur la carte)
    )
    port map (
      clock      => clock_tb,
      reset      => reset_tb,
      bit_tick   => bit_tick_tb,
      bit_sample => bit_sample_tb
    );

  mainMap: entity work.BitStuffer
    port map (
      clock       => clock_tb,
      reset       => reset_tb,
      inBit       => inBit_tb,
      inValid     => inValid_tb,
      stuffEnable => stuffEnable_tb,
      bit_tick    => bit_tick_tb,
      outBit      => outBit_tb,
      inReady     => inReady_tb
    );

  process
    -- Joue le rôle du séquenceur : présente une suite de bits logiques.
    -- Chaque bit reste présenté tant que le stuffer n'a pas répondu
    -- inReady = 1 sur un bit_tick (il est gardé pendant une insertion).
    procedure envoyer(bits : string; en : std_logic) is
    begin
      for i in bits'range loop
        inBit_tb       <= '1' when bits(i) = '1' else '0';
        stuffEnable_tb <= en;
        inValid_tb     <= '1';
        loop
          wait until rising_edge(clock_tb) and bit_tick_tb = '1';
          exit when inReady_tb = '1';
        end loop;
      end loop;
    end procedure;

    -- Repos : plus de bit valide pendant n intervalles
    procedure repos(n : natural) is
    begin
      inValid_tb     <= '0';
      stuffEnable_tb <= '0';
      inBit_tb       <= '1';
      for i in 1 to n loop
        wait until rising_edge(clock_tb) and bit_tick_tb = '1';
      end loop;
    end procedure;

    -- Un test complet : impulsion de début, bits en zone, bits hors zone,
    -- impulsion de fin, puis une pause pour séparer visuellement les tests
    procedure test(n : natural; zone : string; hors_zone : string) is
    begin
      num_test_tb <= n;
      debut_mot_tb <= '1';
      wait until rising_edge(clock_tb);
      debut_mot_tb <= '0';

      envoyer(zone, '1');
      envoyer(hors_zone, '0');

      fin_mot_tb <= '1';
      wait until rising_edge(clock_tb);
      fin_mot_tb <= '0';

      repos(15);   -- pause de 15 bits (1,2 us) entre deux tests
    end procedure;
  begin
    -- Reset pendant 100 ns
    wait for 100 ns;
    reset_tb <= '0';
    repos(5);

    -- Test 1 : six zéros (zone de stuffing), puis un délimiteur hors zone
    -- Entrée  : 000000 | 1
    -- Attendu : 00000 1 0 | 1      (1 inséré après le 5e zéro)
    test(1, "000000", "1");

    -- Test 2 : cinq uns, puis 0 1 (zone), puis délimiteur
    -- Entrée  : 11111 01 | 1
    -- Attendu : 11111 0 01 | 1     (0 inséré, compté dans la série suivante)
    test(2, "1111101", "1");

    -- Test 3 : séquence alternée, aucune insertion
    -- Entrée  : 01010101 | 1
    -- Attendu : 01010101 | 1
    test(3, "01010101", "1");

    -- Test 4 : fin du CRC sur cinq bits identiques, puis délimiteur, ACK
    -- Entrée  : 011111 | 1 11
    -- Attendu : 011111 0 | 1 11    (bit inséré AVANT le délimiteur)
    test(4, "011111", "111");

    -- Test 5 : uns hors zone, aucune insertion même au-delà de cinq
    -- Entrée  : | 1111111
    -- Attendu : | 1111111
    test(5, "", "1111111");

    num_test_tb <= 0;
    assert false report "Fin de la simulation du BitStuffer" severity note;
    wait;
  end process;
end architecture;