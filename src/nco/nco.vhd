----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08/19/2026 05:45:55 PM
-- Design Name: 
-- Module Name: NumericallyControlledOscillator - Behavioral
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

use work.nco_pkg.WAVE_CHOICES;
use work.nco_pkg.WAVE_RESOLUTION;
use work.nco_pkg.PHASE_RESOLUTION;

use work.nco_pkg.PhaseAccumulator;
use work.nco_pkg.WavetableLUT;

entity NumericallyControlledOscillator is
    port (
        clock: in std_logic;
        enable: in std_logic;
        reset: in std_logic;
        phase_start: in std_logic_vector(PHASE_RESOLUTION - 1 downto 0);
        phase_update: in std_logic_vector(PHASE_RESOLUTION - 1 downto 0);
        wave_selection: in std_logic_vector(WAVE_CHOICES - 1 downto 0);
        wave_out: out std_logic_vector( 15 downto 0)
    );
end NumericallyControlledOscillator;

architecture Behavioral of NumericallyControlledOscillator is
    signal phase_out: std_logic_vector(PHASE_RESOLUTION - 1 downto 0);
    signal lut_address: std_logic_vector(WAVE_CHOICES + WAVE_RESOLUTION - 1 downto 0);
begin

    phase_accumulator: PhaseAccumulator
        port map (
            clock => clock,
            enable => enable,
            reset => reset,
            phase_start => phase_start,
            phase_update => phase_update,
            phase_out => phase_out
        );
        
    lut_address <= wave_selection & phase_out(PHASE_RESOLUTION - 1 downto PHASE_RESOLUTION - WAVE_RESOLUTION);
    
    -- vivado ip that allows to instantiate a rom
    -- and read from it
    -- in the rom the wavetables are stored
    wave_generator: WavetableLUT
        port map(
            clka => clock,
            ena => '1',
            addra => lut_address,
            douta => wave_out
        );

end Behavioral;
