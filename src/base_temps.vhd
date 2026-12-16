library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity base_temps is
  generic (
    TICK_HAUT : positive := 100;
    TICK_BAS : positive := 400;
    SAMPLE_HAUT : positive := 500;
    SAMPLE_BAS : positive := 800
  );
  port (
    clock : in std_logic;
    reset : in std_logic;
    bit_tick : out std_logic;
    bit_sample : out std_logic
  );
end entity base_temps;

architecture rtl of base_temps is
  type atv_state_type is (tick1, tick0, sample1, sample0);
  signal atv_state, atv_next_state : atv_state_type := tick1;
  signal count, atv_next_count : unsigned((10) - 1 downto 0) := to_unsigned(0, 10);
begin
  atv_registers: process(clock, reset)
  begin
    if reset = '1' then
      atv_state <= tick1;
      count <= to_unsigned(0, count'length);
    elsif rising_edge(clock) then
      atv_state <= atv_next_state;
      count <= atv_next_count;
    end if;
  end process;

  atv_transition: process(all)
    variable atv_tmp_count : unsigned((10) - 1 downto 0);
  begin
    atv_next_state <= atv_state;
    atv_tmp_count := count;
    case atv_state is
      when tick1 =>
        if (count >= to_unsigned(TICK_HAUT, count'length)) then
          atv_next_state <= tick0;
        elsif (count < to_unsigned(TICK_HAUT, count'length)) then
          atv_next_state <= tick1;
          atv_tmp_count := (atv_tmp_count + to_unsigned(1, atv_tmp_count'length));
        else
          atv_next_state <= tick1;
        end if;
      when tick0 =>
        if (count < to_unsigned(TICK_BAS, count'length)) then
          atv_next_state <= tick0;
          atv_tmp_count := (atv_tmp_count + to_unsigned(1, atv_tmp_count'length));
        elsif (count >= to_unsigned(TICK_BAS, count'length)) then
          atv_next_state <= sample1;
        else
          atv_next_state <= tick0;
        end if;
      when sample1 =>
        if (count < to_unsigned(SAMPLE_HAUT, count'length)) then
          atv_next_state <= sample1;
          atv_tmp_count := (atv_tmp_count + to_unsigned(1, atv_tmp_count'length));
        elsif (count >= to_unsigned(SAMPLE_HAUT, count'length)) then
          atv_next_state <= sample0;
        else
          atv_next_state <= sample1;
        end if;
      when sample0 =>
        if (count >= to_unsigned(SAMPLE_BAS, count'length)) then
          atv_next_state <= tick1;
          atv_tmp_count := to_unsigned(0, atv_tmp_count'length);
        elsif (count < to_unsigned(SAMPLE_BAS, count'length)) then
          atv_next_state <= sample0;
          atv_tmp_count := (atv_tmp_count + to_unsigned(1, atv_tmp_count'length));
        else
          atv_next_state <= sample0;
        end if;
    end case;
    atv_next_count <= atv_tmp_count;
  end process;

  atv_outputs: process(all)
  begin
    case atv_state is
      when tick1 =>
        bit_tick <= '1';
        bit_sample <= '0';
      when tick0 =>
        bit_tick <= '0';
        bit_sample <= '0';
      when sample1 =>
        bit_tick <= '0';
        bit_sample <= '1';
      when sample0 =>
        bit_tick <= '0';
        bit_sample <= '0';
    end case;
  end process;
end architecture rtl;
