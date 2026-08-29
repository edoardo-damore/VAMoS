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

package input_manager_pkg is
    
    component Debouncer is
        generic (
            STABLE_CYCLES: integer := 2_000_000 
        );
        port (
            clock: in std_logic;
            input_signal: in std_logic;
            pulse_out: out std_logic
        );
    end component Debouncer;

    component ADSRInputManager is
        port (
            clock: in std_logic;
            attack_up: in std_logic;
            attack_down: in std_logic;
            decay_up: in std_logic;
            decay_down: in std_logic;
            sustain_up: in std_logic;
            sustain_down: in std_logic;
            release_up: in std_logic;
            release_down: in std_logic;
            attack_level: out unsigned(15 downto 0);
            decay_level: out unsigned(15 downto 0);
            sustain_level: out unsigned(15 downto 0);
            release_level: out unsigned(15 downto 0)
        );
    end component ADSRInputManager;

end package;