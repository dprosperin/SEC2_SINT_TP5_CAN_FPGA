library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Sequenceur is
  generic (
    TEN : positive := 10;
    EIGHT : positive := 8;
    TWO : positive := 2;
    NINE : positive := 9;
    THREE : positive := 3;
    SIXTY_THREE : positive := 63;
    FOURTEEN : positive := 14;
    ONE : positive := 1;
    SIX : positive := 6
  );
  port (
    clock : in std_logic;
    reset : in std_logic;
    start : in std_logic;
    dlc : in unsigned((4) - 1 downto 0);
    dataIn : in unsigned((64) - 1 downto 0);
    bit_tick : in std_logic;
    inReady : in std_logic;
    logicalBit : out std_logic;
    logicalValid : out std_logic;
    stuffEnable : out std_logic
  );
end entity Sequenceur;

architecture rtl of Sequenceur is
  type atv_state_type is (IDLE, SOF, ID, RTR, DLC_state, DATA, CRC_SEQ, CRC_DEL, ACK, EOF, INT, WAIT_BIT_TICK);
  signal atv_state, atv_next_state : atv_state_type := IDLE;
  signal dlc_save, atv_next_dlc_save : unsigned((4) - 1 downto 0) := to_unsigned(0, 4);
  signal dataIn_save, atv_next_dataIn_save : unsigned((64) - 1 downto 0) := to_unsigned(0, 64);
  signal id_save, atv_next_id_save : unsigned((11) - 1 downto 0) := to_unsigned(20, 11);
  signal i, atv_next_i : unsigned((7) - 1 downto 0) := to_unsigned(0, 7);
  signal crc_seq_save, atv_next_crc_seq_save : unsigned((15) - 1 downto 0) := to_unsigned(30547, 15);
begin
  atv_registers: process(clock, reset)
  begin
    if reset = '1' then
      atv_state <= IDLE;
      dlc_save <= to_unsigned(0, dlc_save'length);
      dataIn_save <= to_unsigned(0, dataIn_save'length);
      id_save <= to_unsigned(20, id_save'length);
      i <= to_unsigned(0, i'length);
      crc_seq_save <= to_unsigned(30547, crc_seq_save'length);
    elsif rising_edge(clock) then
      atv_state <= atv_next_state;
      dlc_save <= atv_next_dlc_save;
      dataIn_save <= atv_next_dataIn_save;
      id_save <= atv_next_id_save;
      i <= atv_next_i;
      crc_seq_save <= atv_next_crc_seq_save;
    end if;
  end process;

  atv_transition: process(all)
    variable atv_tmp_dlc_save : unsigned((4) - 1 downto 0);
    variable atv_tmp_dataIn_save : unsigned((64) - 1 downto 0);
    variable atv_tmp_id_save : unsigned((11) - 1 downto 0);
    variable atv_tmp_i : unsigned((7) - 1 downto 0);
    variable atv_tmp_crc_seq_save : unsigned((15) - 1 downto 0);
  begin
    atv_next_state <= atv_state;
    atv_tmp_dlc_save := dlc_save;
    atv_tmp_dataIn_save := dataIn_save;
    atv_tmp_id_save := id_save;
    atv_tmp_i := i;
    atv_tmp_crc_seq_save := crc_seq_save;
    case atv_state is
      when IDLE =>
        if ((start = '1') and (dlc < to_unsigned(NINE, dlc'length))) then
          atv_next_state <= WAIT_BIT_TICK;
          atv_tmp_dataIn_save := dataIn;
          atv_tmp_dlc_save := dlc;
        else
          atv_next_state <= IDLE;
        end if;
      when SOF =>
        if (bit_tick = '0') then
          atv_next_state <= SOF;
        elsif ((bit_tick = '1') and (inReady = '1')) then
          atv_next_state <= ID;
          atv_tmp_i := to_unsigned(TEN, atv_tmp_i'length);
        else
          atv_next_state <= SOF;
        end if;
      when ID =>
        if (((i > to_unsigned(0, i'length)) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= ID;
          atv_tmp_i := (atv_tmp_i - to_unsigned(1, atv_tmp_i'length));
        elsif (((i = to_unsigned(0, i'length)) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= RTR;
          atv_tmp_i := to_unsigned(TWO, atv_tmp_i'length);
        else
          atv_next_state <= ID;
        end if;
      when RTR =>
        if (((i > to_unsigned(0, i'length)) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= RTR;
          atv_tmp_i := (atv_tmp_i - to_unsigned(1, atv_tmp_i'length));
        elsif (((i = to_unsigned(0, i'length)) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= DLC_state;
          atv_tmp_i := to_unsigned(THREE, atv_tmp_i'length);
        else
          atv_next_state <= RTR;
        end if;
      when DLC_state =>
        if (((i > to_unsigned(0, i'length)) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= DLC_state;
          atv_tmp_i := (atv_tmp_i - to_unsigned(1, atv_tmp_i'length));
        elsif ((((i = to_unsigned(0, i'length)) and (dlc_save > to_unsigned(0, i'length))) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= DATA;
          atv_tmp_i := to_unsigned(SIXTY_THREE, atv_tmp_i'length);
        elsif ((((i = to_unsigned(0, i'length)) and (dlc_save = to_unsigned(0, i'length))) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= CRC_SEQ;
          atv_tmp_i := to_unsigned(FOURTEEN, atv_tmp_i'length);
        else
          atv_next_state <= DLC_state;
        end if;
      when DATA =>
        if (((i = (to_unsigned(64, i'length) - shift_left(resize(dlc_save, i'length), 3))) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= CRC_SEQ;
          atv_tmp_i := to_unsigned(FOURTEEN, atv_tmp_i'length);
        elsif (((i > (to_unsigned(64, i'length) - shift_left(resize(dlc_save, i'length), 3))) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= DATA;
          atv_tmp_i := (atv_tmp_i - to_unsigned(1, atv_tmp_i'length));
        else
          atv_next_state <= DATA;
        end if;
      when CRC_SEQ =>
        if (((i > to_unsigned(0, i'length)) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= CRC_SEQ;
          atv_tmp_i := (atv_tmp_i - to_unsigned(1, atv_tmp_i'length));
        elsif (((i = to_unsigned(0, i'length)) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= CRC_DEL;
        else
          atv_next_state <= CRC_SEQ;
        end if;
      when CRC_DEL =>
        if ((bit_tick = '1') and (inReady = '1')) then
          atv_next_state <= ACK;
          atv_tmp_i := to_unsigned(ONE, atv_tmp_i'length);
        else
          atv_next_state <= CRC_DEL;
        end if;
      when ACK =>
        if (((i > to_unsigned(0, i'length)) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= ACK;
          atv_tmp_i := (atv_tmp_i - to_unsigned(1, atv_tmp_i'length));
        elsif (((i = to_unsigned(0, i'length)) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= EOF;
          atv_tmp_i := to_unsigned(SIX, atv_tmp_i'length);
        else
          atv_next_state <= ACK;
        end if;
      when EOF =>
        if (((i > to_unsigned(0, i'length)) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= EOF;
          atv_tmp_i := (atv_tmp_i - to_unsigned(1, atv_tmp_i'length));
        elsif (((i = to_unsigned(0, i'length)) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= INT;
          atv_tmp_i := to_unsigned(TWO, atv_tmp_i'length);
        else
          atv_next_state <= EOF;
        end if;
      when INT =>
        if (((i = to_unsigned(0, i'length)) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= IDLE;
        elsif (((i > to_unsigned(0, i'length)) and (bit_tick = '1')) and (inReady = '1')) then
          atv_next_state <= INT;
          atv_tmp_i := (atv_tmp_i - to_unsigned(1, atv_tmp_i'length));
        else
          atv_next_state <= INT;
        end if;
      when WAIT_BIT_TICK =>
        if (bit_tick = '1') then
          atv_next_state <= SOF;
        else
          atv_next_state <= WAIT_BIT_TICK;
        end if;
    end case;
    atv_next_dlc_save <= atv_tmp_dlc_save;
    atv_next_dataIn_save <= atv_tmp_dataIn_save;
    atv_next_id_save <= atv_tmp_id_save;
    atv_next_i <= atv_tmp_i;
    atv_next_crc_seq_save <= atv_tmp_crc_seq_save;
  end process;

  atv_outputs: process(all)
  begin
    case atv_state is
      when IDLE =>
        logicalBit <= '1';
        logicalValid <= '0';
        stuffEnable <= '0';
      when SOF =>
        logicalBit <= '0';
        logicalValid <= '1';
        stuffEnable <= '1';
      when ID =>
        logicalBit <= id_save(to_integer(i));
        logicalValid <= '1';
        stuffEnable <= '1';
      when RTR =>
        logicalBit <= '0';
        logicalValid <= '1';
        stuffEnable <= '1';
      when DLC_state =>
        logicalBit <= dlc_save(to_integer(i));
        logicalValid <= '1';
        stuffEnable <= '1';
      when DATA =>
        logicalBit <= dataIn_save(to_integer(i));
        logicalValid <= '1';
        stuffEnable <= '1';
      when CRC_SEQ =>
        logicalBit <= crc_seq_save(to_integer(i));
        logicalValid <= '1';
        stuffEnable <= '1';
      when CRC_DEL =>
        logicalBit <= '1';
        logicalValid <= '1';
        stuffEnable <= '0';
      when ACK =>
        logicalBit <= '1';
        logicalValid <= '1';
        stuffEnable <= '0';
      when EOF =>
        logicalBit <= '1';
        logicalValid <= '1';
        stuffEnable <= '0';
      when INT =>
        logicalBit <= '1';
        logicalValid <= '1';
        stuffEnable <= '0';
      when WAIT_BIT_TICK =>
        logicalBit <= '1';
        logicalValid <= '0';
        stuffEnable <= '0';
    end case;
  end process;
end architecture rtl;