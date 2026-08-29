----------------------------------------------------------------------------------
-- Company:
-- Engineer:
--
-- Create Date: 08/19/2026 05:45:55 PM
-- Design Name: VAMoS
-- Module Name: high_level_modules_pkg
-- Project Name:
-- Target Devices: Arty A7-100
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
use IEEE.NUMERIC_STD.ALL;

use work.nco_pkg.WAVE_CHOICES;

package high_level_modules_pkg is
    
    -- each module groups together smaller modules (except i2s but that is for consistency)

    component MIDIInput is
        port (
            clock: in std_logic;
            rx: in std_logic;
            note_on: out std_logic;
            note_off: out std_logic;
            note_number: out std_logic_vector(6 downto 0);
            velocity: out std_logic_vector(6 downto 0)
        );
    end component MIDIInput;

    component SynthVoice is
        port (
            clock: in std_logic;
            sample_req: in std_logic;
            note_on: in std_logic;
            note_off: in std_logic;
            note_number: in std_logic_vector(6 downto 0);
            wave_selection: in std_logic_vector(WAVE_CHOICES - 1 downto 0);
            attack_level: in unsigned(15 downto 0);
            decay_level: in unsigned(15 downto 0);
            sustain_level: in unsigned(15 downto 0);
            release_level: in unsigned(15 downto 0);
            audio_out: out std_logic_vector(15 downto 0)
        );
    end component SynthVoice;

    component I2SOutput is
        port (
            clock: in std_logic;
            reset: in std_logic;
            audio_in: in std_logic_vector(15 downto 0);
            sample_req: out std_logic;
            i2s_bclk: out std_logic;
            i2s_lrclk: out std_logic;
            i2s_sdata: out std_logic
        );
    end component I2SOutput;

end package;
