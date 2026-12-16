-- Base de temps pédagogique pour TP CAN classique.
-- Horloge nominale 100 MHz, 125 kbit/s : BIT_CYCLES = 800.
-- bit_tick et bit_sample sont des validations sur UN cycle de clock,
-- et non des horloges. Utiliser clock pour tous les automates.
library ieee;
use ieee.std_logic_1164.all;

entity CanBitTime is
  generic (
    BIT_CYCLES : positive := 800
  );
  port (
    clock      : in  std_logic;
    reset      : in  std_logic; -- actif à l'état haut, asynchrone
    bit_tick   : out std_logic;
    bit_sample : out std_logic
  );
end entity;

architecture rtl of CanBitTime is
  signal phase : natural range 0 to BIT_CYCLES - 1 := 0;
begin
  assert BIT_CYCLES >= 2
    report "BIT_CYCLES doit etre au moins egal a 2"
    severity failure;

  process(clock, reset)
  begin
    if reset = '1' then
      phase <= 0;
    elsif rising_edge(clock) then
      if phase = BIT_CYCLES - 1 then
        phase <= 0;
      else
        phase <= phase + 1;
      end if;
    end if;
  end process;

  bit_tick <= '1' when (phase = BIT_CYCLES - 1 and reset = '0') else '0';
  bit_sample <= '1' when (phase = (BIT_CYCLES / 2) - 1 and reset = '0') else '0';
end architecture;
