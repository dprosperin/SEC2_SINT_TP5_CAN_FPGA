library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity BitStuffer is
  port (
    clock : in std_logic;
    reset : in std_logic;
    inBit : in std_logic;
    inValid : in std_logic;
    stuffEnable : in std_logic;
    bit_tick : in std_logic;
    outBit : out std_logic;
    inReady : out std_logic
  );
end entity BitStuffer;

architecture rtl of BitStuffer is
  type atv_state_type is (IDLE, STUFF_DISABLE, CPT, ADD_BIT);
  signal atv_state, atv_next_state : atv_state_type := IDLE;
  signal inBit_save, atv_next_inBit_save : std_logic := '0';
  signal cpt_bit, atv_next_cpt_bit : unsigned((3) - 1 downto 0) := to_unsigned(0, 3);
  signal type_bit, atv_next_type_bit : std_logic := '0';
begin
  atv_registers: process(clock, reset)
  begin
    if reset = '1' then
      atv_state <= IDLE;
      inBit_save <= '0';
      cpt_bit <= to_unsigned(0, cpt_bit'length);
      type_bit <= '0';
    elsif rising_edge(clock) then
      atv_state <= atv_next_state;
      inBit_save <= atv_next_inBit_save;
      cpt_bit <= atv_next_cpt_bit;
      type_bit <= atv_next_type_bit;
    end if;
  end process;

  atv_transition: process(all)
    variable atv_tmp_inBit_save : std_logic;
    variable atv_tmp_cpt_bit : unsigned((3) - 1 downto 0);
    variable atv_tmp_type_bit : std_logic;
  begin
    atv_next_state <= atv_state;
    atv_tmp_inBit_save := inBit_save;
    atv_tmp_cpt_bit := cpt_bit;
    atv_tmp_type_bit := type_bit;
    case atv_state is
      when IDLE =>
        if (((bit_tick = '1') and (inValid = '1')) and (stuffEnable = '0')) then
          atv_next_state <= STUFF_DISABLE;
          atv_tmp_inBit_save := inBit;
        elsif (((bit_tick = '1') and (inValid = '1')) and (stuffEnable = '1')) then
          atv_next_state <= CPT;
          atv_tmp_cpt_bit := to_unsigned(1, atv_tmp_cpt_bit'length);
          atv_tmp_inBit_save := inBit;
          atv_tmp_type_bit := inBit;
        else
          atv_next_state <= IDLE;
        end if;
      when STUFF_DISABLE =>
        if ((bit_tick = '1') and (inValid = '0')) then
          atv_next_state <= IDLE;
        elsif (((bit_tick = '1') and (inValid = '1')) and (stuffEnable = '0')) then
          atv_next_state <= STUFF_DISABLE;
          atv_tmp_inBit_save := inBit;
        elsif (((bit_tick = '1') and (inValid = '1')) and (stuffEnable = '1')) then
          atv_next_state <= CPT;
          atv_tmp_cpt_bit := to_unsigned(1, atv_tmp_cpt_bit'length);
          atv_tmp_inBit_save := inBit;
          atv_tmp_type_bit := inBit;
        else
          atv_next_state <= STUFF_DISABLE;
        end if;
      when CPT =>
        if (((((bit_tick = '1') and (inValid = '1')) and (stuffEnable = '1')) and (inBit = type_bit)) and (cpt_bit = to_unsigned(4, cpt_bit'length))) then
          atv_next_state <= ADD_BIT;
          atv_tmp_inBit_save := inBit;
        elsif (((bit_tick = '1') and (inValid = '1')) and (stuffEnable = '0')) then
          atv_next_state <= STUFF_DISABLE;
          atv_tmp_inBit_save := inBit;
        elsif (((((bit_tick = '1') and (inValid = '1')) and (stuffEnable = '1')) and (inBit = type_bit)) and (cpt_bit /= to_unsigned(4, cpt_bit'length))) then
          atv_next_state <= CPT;
          atv_tmp_cpt_bit := (atv_tmp_cpt_bit + to_unsigned(1, atv_tmp_cpt_bit'length));
          atv_tmp_inBit_save := inBit;
        elsif ((((bit_tick = '1') and (inValid = '1')) and (stuffEnable = '1')) and (type_bit = not inBit)) then
          atv_next_state <= CPT;
          atv_tmp_cpt_bit := to_unsigned(1, atv_tmp_cpt_bit'length);
          atv_tmp_inBit_save := inBit;
          atv_tmp_type_bit := inBit;
        elsif ((bit_tick = '1') and (inValid = '0')) then
          atv_next_state <= IDLE;
        else
          atv_next_state <= CPT;
        end if;
      when ADD_BIT =>
        if (bit_tick = '1') then
          atv_next_state <= CPT;
          atv_tmp_cpt_bit := to_unsigned(1, atv_tmp_cpt_bit'length);
          atv_tmp_inBit_save := not atv_tmp_type_bit;
          atv_tmp_type_bit := not atv_tmp_type_bit;
        else
          atv_next_state <= ADD_BIT;
        end if;
    end case;
    atv_next_inBit_save <= atv_tmp_inBit_save;
    atv_next_cpt_bit <= atv_tmp_cpt_bit;
    atv_next_type_bit <= atv_tmp_type_bit;
  end process;

  atv_outputs: process(all)
  begin
    case atv_state is
      when IDLE =>
        outBit <= '1';
        inReady <= '1';
      when STUFF_DISABLE =>
        outBit <= inBit_save;
        inReady <= '1';
      when CPT =>
        outBit <= inBit_save;
        inReady <= '1';
      when ADD_BIT =>
        outBit <= inBit_save;
        inReady <= '0';
    end case;
  end process;
end architecture rtl;