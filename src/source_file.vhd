library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity source_file is
    Port ( clk : in STD_LOGIC;
           led0 : out STD_LOGIC);
end source_file;

architecture Behavioral of source_file is

signal led : STD_LOGIC :='0' ;

begin
led0 <= led;

commande_led : process(clk)
begin
    if rising_edge(clk) then
        led <= not led;
    end if;
end process;

end Behavioral;