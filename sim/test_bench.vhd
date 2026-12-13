library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity test_bench is
-- Port ( );
end test_bench;

architecture Behavioral of test_bench is

component source_file is
    Port ( clk : in STD_LOGIC;
           led0 : out STD_LOGIC);
end component;

signal horloge : std_logic :='0';
signal laLED : std_logic;

begin
mainMap : source_file port map (horloge,laLED);

horloge_100MHZ : process begin
    wait for 5ns ;
    horloge <= not horloge;
end process ;

end Behavioral;