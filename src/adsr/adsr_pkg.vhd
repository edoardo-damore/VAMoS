----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08/19/2026 05:45:55 PM
-- Design Name: 
-- Module Name: 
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

package adsr_pkg is

    component ADSREnvelope is
        port (
            clock: in std_logic;
            -- audio sample rate
            sample_tick: in std_logic;
            -- asdr parameters
            attack_level_per_cycle: in unsigned(15 downto 0);
            decay_level_per_cycle: in unsigned(15 downto 0);
            sustain_level: in unsigned(15 downto 0);
            release_level_per_cycle: in unsigned(15 downto 0);
            -- midi inputs
            note_on: in std_logic;
            note_off: in std_logic;
            -- oscillator input
            waveform_in: in std_logic_vector(15 downto 0);
            -- final output
            waveform_out: out std_logic_vector(15 downto 0)
        );
    end component ADSREnvelope;

end package;