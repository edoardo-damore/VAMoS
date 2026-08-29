----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08/18/2026 12:24:08 PM
-- Design Name: 
-- Module Name: PhaseAccumulator - Behavioral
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

use work.nco_pkg.PHASE_RESOLUTION;

entity PhaseAccumulator is
    port (
        clock: in std_logic;
        -- ~ 48 kHz clock enable
        enable: in std_logic;
        -- reset = '1' restarts the accumulation
        reset: in std_logic;
        phase_start: in std_logic_vector(PHASE_RESOLUTION - 1 downto 0);
        phase_update: in std_logic_vector(PHASE_RESOLUTION - 1 downto 0);
        phase_out: out std_logic_vector(PHASE_RESOLUTION - 1 downto 0)
    );
end PhaseAccumulator;

architecture Behavioral of PhaseAccumulator is
    signal phase_register: unsigned(PHASE_RESOLUTION - 1 downto 0) := (others => '0');
begin
    process(clock)
    begin
        if rising_edge(clock) then
            if reset = '1' then
                phase_register <= unsigned(phase_start);
            elsif enable = '1' then
                phase_register <= phase_register + unsigned(phase_update);
            end if;
        end if;
    end process;

    phase_out <= std_logic_vector(phase_register);
end architecture Behavioral;
