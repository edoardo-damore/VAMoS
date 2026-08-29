----------------------------------------------------------------------------------
-- Company:
-- Engineer:
--
-- Create Date: 08/21/2026 05:31:41 PM
-- Design Name: VAMoS
-- Module Name: top - Behavioral
-- Project Name:
-- Target Devices: Arty A7-100
-- Tool Versions:
-- Description:
--
-- Dependencies:
--
-- Revision:
-- Revision 
-- Additional Comments:
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

use work.high_level_modules_pkg.MIDIInput;
use work.high_level_modules_pkg.SynthVoice;
use work.high_level_modules_pkg.I2SOutput;

use work.input_manager_pkg.ADSRInputManager;

use work.uart_pkg.UARTTransmitter;

entity top is
    port (
        clock: in std_logic;
        reset_btn: in std_logic;
        -- UART RX from FT2232 (pin A9)
        rx: in std_logic;
        -- waveform select
        sw: in std_logic_vector(1 downto 0);
        -- ADSR button inputs (2 per parameter, active high, via Pmod)
        attack_up: in std_logic;
        attack_down: in std_logic;
        decay_up: in std_logic;
        decay_down: in std_logic;
        sustain_up: in std_logic;
        sustain_down: in std_logic;
        release_up: in std_logic;
        release_down: in std_logic;
        -- I2S outputs
        i2s_bclk: out std_logic;
        i2s_lrclk: out std_logic;
        i2s_sdata: out std_logic;
        -- UART audio monitor (2 Mbaud, remove when PCM5102A is in use)
        tx: out std_logic
    );
end top;

architecture Behavioral of top is

    signal sample_req: std_logic;

    -- MIDI events
    signal note_on: std_logic;
    signal note_off: std_logic;
    signal note_number: std_logic_vector(6 downto 0);
    signal velocity: std_logic_vector(6 downto 0);

    -- ADSR parameters from button controller
    signal attack_level: unsigned(15 downto 0);
    signal decay_level: unsigned(15 downto 0);
    signal sustain_level: unsigned(15 downto 0);
    signal release_level: unsigned(15 downto 0);

    -- audio between SynthVoice and I2SOutput
    signal audio_data: std_logic_vector(15 downto 0);

begin

    -- rx-input from uart is parsed into midi notes
    midi_input_inst: MIDIInput
        port map (
            clock => clock,
            rx => rx,
            note_on => note_on,
            note_off => note_off,
            note_number => note_number,
            velocity => velocity
        );

    -- buttons control the ADSR parameters
    adsr_ctrl_inst: ADSRInputManager
        port map (
            clock => clock,
            attack_up => attack_up,
            attack_down => attack_down,
            decay_up => decay_up,
            decay_down => decay_down,
            sustain_up => sustain_up,
            sustain_down => sustain_down,
            release_up => release_up,
            release_down => release_down,
            attack_level => attack_level,
            decay_level => decay_level,
            sustain_level => sustain_level,
            release_level => release_level
        );

    -- instance of nco + WavetableLUT + ADSR
    voice_inst: SynthVoice
        port map (
            clock => clock,
            sample_req => sample_req,
            note_on => note_on,
            note_off => note_off,
            note_number => note_number,
            wave_selection => sw,
            attack_level => attack_level,
            decay_level => decay_level,
            sustain_level => sustain_level,
            release_level => release_level,
            audio_out => audio_data
        );

    -- uart tx module for sending back the audio signal
    uart_tx_inst: UARTTransmitter
        port map (
            clock      => clock,
            sample_req => sample_req,
            data_in    => audio_data,
            tx         => tx
        );

    -- module for generating i2s protocol signals
    i2s_inst: I2SOutput
        port map (
            clock => clock,
            reset => reset_btn,
            audio_in => audio_data,
            sample_req => sample_req,
            i2s_bclk => i2s_bclk,
            i2s_lrclk => i2s_lrclk,
            i2s_sdata => i2s_sdata
        );

end Behavioral;
