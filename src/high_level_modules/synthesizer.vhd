----------------------------------------------------------------------------------
-- Company:
-- Engineer:
--
-- Create Date: 08/19/2026 05:45:55 PM
-- Design Name: VAMoS
-- Module Name: SynthVoice - Behavioral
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

use work.nco_pkg.PHASE_RESOLUTION;
use work.nco_pkg.WAVE_CHOICES;
use work.nco_pkg.NumericallyControlledOscillator;
use work.midi_pkg.all;   -- NOTE_PHASE_LUT + PhaseArray
use work.adsr_pkg.ADSREnvelope;

entity SynthVoice is
    port (
        clock: in std_logic;
        sample_req: in std_logic;
        -- midi events
        note_on: in std_logic;
        note_off: in std_logic;
        note_number: in std_logic_vector(6 downto 0);
        -- waveform select
        wave_selection: in std_logic_vector(WAVE_CHOICES - 1 downto 0);
        -- adsr parameters
        attack_level: in unsigned(15 downto 0);
        decay_level: in unsigned(15 downto 0);
        sustain_level: in unsigned(15 downto 0);
        release_level: in unsigned(15 downto 0);
        -- audio output
        audio_out: out std_logic_vector(15 downto 0)
    );
end SynthVoice;

architecture Behavioral of SynthVoice is
    signal active_note: std_logic_vector(6 downto 0) := (others => '0');
    signal phase_update: std_logic_vector(PHASE_RESOLUTION - 1 downto 0);
    signal phase_start: std_logic_vector(PHASE_RESOLUTION - 1 downto 0) := (others => '0');
    signal wave_out: std_logic_vector(15 downto 0);
begin

    -- latch note number on note_on; lookup phase_update combinatorially
    process(clock)
    begin
        if rising_edge(clock) then
            if note_on = '1' then
                active_note <= note_number;
            end if;
        end if;
    end process;

    phase_update <= NOTE_PHASE_LUT(to_integer(unsigned(active_note)));

    nco_inst: NumericallyControlledOscillator
        port map (
            clock => clock,
            enable => sample_req,
            reset => note_on,
            phase_start => phase_start,
            phase_update => phase_update,
            wave_selection => wave_selection,
            wave_out => wave_out
        );

    adsr_inst: ADSREnvelope
        port map (
            clock => clock,
            sample_tick => sample_req,
            attack_level_per_cycle => attack_level,
            decay_level_per_cycle => decay_level,
            sustain_level => sustain_level,
            release_level_per_cycle => release_level,
            note_on => note_on,
            note_off => note_off,
            waveform_in => wave_out,
            waveform_out => audio_out
        );

end architecture Behavioral;
