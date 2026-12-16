library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity blink is
  generic (
    HALF_PERIOD : positive := 50000000
  );
  port (
    clock : in std_logic;
    reset : in std_logic;
    led0 : out std_logic
  );
end entity blink;

architecture rtl of blink is
  type atv_state_type is (LEDBas, LEDHaut);
  signal atv_state, atv_next_state : atv_state_type := LEDBas;
  signal count, atv_next_count : unsigned((26) - 1 downto 0) := to_unsigned(0, 26);
begin
  atv_registers: process(clock, reset)
  begin
    if reset = '1' then
      atv_state <= LEDBas;
      count <= to_unsigned(0, count'length);
    elsif rising_edge(clock) then
      atv_state <= atv_next_state;
      count <= atv_next_count;
    end if;
  end process;

  atv_transition: process(all)
    variable atv_tmp_count : unsigned((26) - 1 downto 0);
  begin
    atv_next_state <= atv_state;
    atv_tmp_count := count;
    case atv_state is
      when LEDBas =>
        if (count >= to_unsigned(HALF_PERIOD, count'length)) then
          atv_next_state <= LEDHaut;
          atv_tmp_count := to_unsigned(0, atv_tmp_count'length);
        elsif (count < to_unsigned(HALF_PERIOD, count'length)) then
          atv_next_state <= LEDBas;
          atv_tmp_count := (atv_tmp_count + to_unsigned(1, atv_tmp_count'length));
        else
          atv_next_state <= LEDBas;
        end if;
      when LEDHaut =>
        if (count >= to_unsigned(HALF_PERIOD, count'length)) then
          atv_next_state <= LEDBas;
          atv_tmp_count := to_unsigned(0, atv_tmp_count'length);
        elsif (count < to_unsigned(HALF_PERIOD, count'length)) then
          atv_next_state <= LEDHaut;
          atv_tmp_count := (atv_tmp_count + to_unsigned(1, atv_tmp_count'length));
        else
          atv_next_state <= LEDHaut;
        end if;
    end case;
    atv_next_count <= atv_tmp_count;
  end process;

  atv_outputs: process(all)
  begin
    case atv_state is
      when LEDBas =>
        led0 <= '0';
      when LEDHaut =>
        led0 <= '1';
    end case;
  end process;
end architecture rtl;