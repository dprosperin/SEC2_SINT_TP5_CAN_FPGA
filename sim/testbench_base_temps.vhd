library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity testbench_base_temps is
--  Port ( );
end testbench_base_temps;

architecture Behavioral of testbench_base_temps is
    signal reset_tb: std_logic := '0';
    signal clock_tb : std_logic := '0';
    signal bit_tick_tb: std_logic := '0';
    signal bit_sample_tb : std_logic := '0';
begin
    base_temps : entity work.base_temps
        port map (
               reset => reset_tb,
               clock => clock_tb,
               bit_tick => bit_tick_tb,
               bit_sample => bit_sample_tb
               );
   

    clk_10ns : process
    begin
        clock_tb <= '1';
        wait for 5 ns;
        clock_tb <= '0';
        wait for 5 ns;
    end process; 

end Behavioral;
