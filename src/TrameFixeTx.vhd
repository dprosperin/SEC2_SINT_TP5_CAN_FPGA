library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity TrameFixeTx is
  generic (
    FIFTY_SEVEN : positive := 57
  );
  port (
    clock : in std_logic;
    reset : in std_logic;
    start : in std_logic;
    bit_tick : in std_logic;
    cantx : out std_logic;
    busy : out std_logic
  );
end entity TrameFixeTx;

architecture rtl of TrameFixeTx is
  type atv_state_type is (IDLE, SEND_DATA_IN, WAIT_BIT_TICK);
  signal atv_state, atv_next_state : atv_state_type := IDLE;
  signal i, atv_next_i : unsigned((6) - 1 downto 0) := to_unsigned(0, 6);
  signal trame_fixe, atv_next_trame_fixe : unsigned((58) - 1 downto 0) := "0000010010100000100010000010011110111010100111111111111111";
begin
  atv_registers: process(clock, reset)
  begin
    if reset = '1' then
      atv_state <= IDLE;
      i <= to_unsigned(0, i'length);
      trame_fixe <= "0000010010100000100010000010011110111010100111111111111111";
    elsif rising_edge(clock) then
      atv_state <= atv_next_state;
      i <= atv_next_i;
      trame_fixe <= atv_next_trame_fixe;
    end if;
  end process;

  atv_transition: process(all)
    variable atv_tmp_i : unsigned((6) - 1 downto 0);
    variable atv_tmp_trame_fixe : unsigned((58) - 1 downto 0);
  begin
    atv_next_state <= atv_state;
    atv_tmp_i := i;
    atv_tmp_trame_fixe := trame_fixe;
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
          atv_tmp_i := to_unsigned(FIFTY_SEVEN, atv_tmp_i'length);
        else
          atv_next_state <= WAIT_BIT_TICK;
        end if;
    end case;
    atv_next_i <= atv_tmp_i;
    atv_next_trame_fixe <= atv_tmp_trame_fixe;
  end process;

  atv_outputs: process(all)
  begin
    case atv_state is
      when IDLE =>
        cantx <= '1';
        busy <= '0';
      when SEND_DATA_IN =>
        cantx <= trame_fixe(to_integer(i));
        busy <= '1';
      when WAIT_BIT_TICK =>
        cantx <= '1';
        busy <= '1';
    end case;
  end process;
end architecture rtl;
