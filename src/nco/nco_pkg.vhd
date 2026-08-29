----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08/20/2026 10:00:27 AM
-- Design Name: 
-- Module Name: nco_pkg - Behavioral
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

package nco_pkg is
    -- module constants

    constant WAVE_RESOLUTION: integer := 10;
    constant PHASE_RESOLUTION: integer := 32;
    constant WAVE_CHOICES: integer := 2;

    -- vivado ip

    component WavetableLUT is
        port ( 
            clka : in std_logic;
            ena : in std_logic;
            addra : in std_logic_vector ( WAVE_CHOICES + WAVE_RESOLUTION - 1 downto 0 );
            douta : out std_logic_vector ( 15 downto 0 )
        );
    end component WavetableLUT;
    -- module components

    component PhaseAccumulator is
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
    end component PhaseAccumulator;
    
    component NumericallyControlledOscillator is
        port (
            clock: in std_logic;
            -- ~ 48 kHz clock enable
            enable: in std_logic;
            reset: in std_logic;
            phase_start: in std_logic_vector(PHASE_RESOLUTION - 1 downto 0);
            phase_update: in std_logic_vector(PHASE_RESOLUTION - 1 downto 0);
            wave_selection: in std_logic_vector(WAVE_CHOICES - 1 downto 0);
            wave_out: out std_logic_vector( 15 downto 0)
        );
    end component NumericallyControlledOscillator;
end package;