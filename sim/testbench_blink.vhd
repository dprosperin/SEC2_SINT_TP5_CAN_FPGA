library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity testbench_blink is
--  Port ( );
end testbench_blink;

architecture Behavioral of testbench_blink is
    signal reset_tb: std_logic;
    signal clock_tb : std_logic := '0';
    signal led0_tb : std_logic;
begin
    blink : entity work.blink
     generic map (HALF_PERIOD => 50)
        port map (
               reset => reset_tb,
               clock => clock_tb,
               led0 =>  led0_tb
               );
    
    processs_reset : process
    begin
        reset_tb <= '0';
        wait for 2000 ms;
        reset_tb <= '1';
        wait; 
    end process;

    clk_10ns : process
    begin
        clock_tb <= '1';
        wait for 5 ns;
        clock_tb <= '0';
        wait for 5 ns;
    end process; 

end Behavioral;
