----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08/19/2026 05:45:55 PM
-- Design Name: 
-- Module Name: Debouncer - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;


entity Debouncer is
    generic (
        STABLE_CYCLES: integer := 2_000_000 -- 20 ms at 100 MHz
    ); 
    port (
        clock: in std_logic;
        input_signal: in std_logic;
        pulse_out: out std_logic 
    );
end Debouncer;

architecture Behavioral of Debouncer is
    signal counter: integer range 0 to STABLE_CYCLES := 0;
    signal stable_val: std_logic := '0';
    signal prev_stable: std_logic := '0';
begin

    process(clock)
    begin
        if rising_edge(clock) then
            prev_stable <= stable_val;
            pulse_out   <= '0';

            if input_signal /= stable_val then
                if counter = STABLE_CYCLES then
                    stable_val <= input_signal;
                    counter    <= 0;
                else
                    counter <= counter + 1;
                end if;
            else
                -- any bounce resets the count
                counter <= 0;
            end if;

            -- 1-cycle pulse on stable rising edge
            if stable_val = '1' and prev_stable = '0' then
                pulse_out <= '1';
            end if;
        end if;
    end process;

end architecture Behavioral;
