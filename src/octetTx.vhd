library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity OctetTx is
  generic (
    SEVEN : positive := 7
  );
  port (
    clock : in std_logic;
    reset : in std_logic;
    start : in std_logic;
    dataIn : in unsigned((8) - 1 downto 0);
    bit_tick : in std_logic;
    tx : out std_logic;
    busy : out std_logic
  );
end entity OctetTx;

architecture rtl of OctetTx is
  type atv_state_type is (IDLE, SEND_DATA_IN, WAIT_BIT_TICK);
  signal atv_state, atv_next_state : atv_state_type := IDLE;
  signal i, atv_next_i : unsigned((3) - 1 downto 0) := to_unsigned(0, 3);
  signal dataIn_save, atv_next_dataIn_save : unsigned((8) - 1 downto 0) := to_unsigned(0, 8);
begin
  atv_registers: process(clock, reset)
  begin
    if reset = '1' then
      atv_state <= IDLE;
      i <= to_unsigned(0, i'length);
      dataIn_save <= to_unsigned(0, dataIn_save'length);
    elsif rising_edge(clock) then
      atv_state <= atv_next_state;
      i <= atv_next_i;
      dataIn_save <= atv_next_dataIn_save;
    end if;
  end process;

  atv_transition: process(all)
    variable atv_tmp_i : unsigned((3) - 1 downto 0);
    variable atv_tmp_dataIn_save : unsigned((8) - 1 downto 0);
  begin
    atv_next_state <= atv_state;
    atv_tmp_i := i;
    atv_tmp_dataIn_save := dataIn_save;
    case atv_state is
      when IDLE =>
        if (start = '0') then
          atv_next_state <= IDLE;
        elsif (start = '1') then
          atv_next_state <= WAIT_BIT_TICK;
        else
          atv_next_state <= IDLE;
        end if;
      when SEND_DATA_IN =>
        if ((i > to_unsigned(0, i'length)) and (bit_tick = '1')) then
          atv_next_state <= SEND_DATA_IN;
          atv_tmp_i := (atv_tmp_i - to_unsigned(1, atv_tmp_i'length));
        elsif ((i = to_unsigned(0, i'length)) and (bit_tick = '1')) then
          atv_next_state <= IDLE;
        else
          atv_next_state <= SEND_DATA_IN;
        end if;
      when WAIT_BIT_TICK =>
        if (bit_tick = '1') then
          atv_next_state <= SEND_DATA_IN;
          atv_tmp_i := to_unsigned(SEVEN, atv_tmp_i'length);
          atv_tmp_dataIn_save := dataIn;
        else
          atv_next_state <= WAIT_BIT_TICK;
        end if;
    end case;
    atv_next_i <= atv_tmp_i;
    atv_next_dataIn_save <= atv_tmp_dataIn_save;
  end process;

  atv_outputs: process(all)
  begin
    case atv_state is
      when IDLE =>
        tx <= '0';
        busy <= '0';
      when SEND_DATA_IN =>
        tx <= dataIn_save(to_integer(i));
        busy <= '1';
      when WAIT_BIT_TICK =>
        tx <= '0';
        busy <= '1';
    end case;
  end process;
end architecture rtl;
