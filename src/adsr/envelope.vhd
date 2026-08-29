----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08/19/2026 05:45:55 PM
-- Design Name: 
-- Module Name: ADSREnvelope - Behavioral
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


entity ADSREnvelope is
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
end ADSREnvelope;

architecture Behavioral of ADSREnvelope is
    type StateType is (s_IDLE, s_START, s_ATTACK, s_DECAY, s_SUSTAIN, s_RELEASE);
    signal current_state: StateType := s_IDLE;
    signal amplitude_level: unsigned(15 downto 0) := (others => '0');
    constant min_amplitude_level: unsigned(15 downto 0) := (others => '0');
    constant max_amplitude_level: unsigned(15 downto 0) := (others => '1');
    -- internal signals
    signal attack_level_per_cycle_internal: unsigned(15 downto 0);
    signal decay_level_per_cycle_internal: unsigned(15 downto 0);
    signal sustain_level_internal: unsigned(15 downto 0);
    signal release_level_per_cycle_internal: unsigned(15 downto 0);
    signal waveform_internal: signed(32 downto 0);
    signal note_on_latch  : std_logic := '0';
    signal note_off_latch : std_logic := '0';
begin

    process(clock)
    begin
        if (rising_edge(clock)) then
            -- latch midi pulses immediately so they are never missed
            if (note_on  = '1') then note_on_latch  <= '1'; end if;
            if (note_off = '1') then note_off_latch <= '1'; end if;

            if (sample_tick = '1') then
                case current_state is
                    when s_IDLE =>
                        if (note_on_latch = '1' or note_on = '1') then
                            current_state <= s_START;
                        end if;

                    when s_START =>
                        current_state <= s_ATTACK;
                        amplitude_level <= (others => '0');
                        -- get parameters
                        attack_level_per_cycle_internal <= attack_level_per_cycle;
                        decay_level_per_cycle_internal <= decay_level_per_cycle;
                        sustain_level_internal <= sustain_level;
                        release_level_per_cycle_internal <= release_level_per_cycle;

                    when s_ATTACK =>
                        if (note_off_latch = '1' or note_off = '1') then
                            -- early release
                            current_state <= s_RELEASE;
                        elsif (amplitude_level < max_amplitude_level - attack_level_per_cycle_internal) then
                            -- increasing amplitude until max
                            amplitude_level <= amplitude_level + attack_level_per_cycle_internal;
                        else
                            -- reached max amplitude, starting decay
                            amplitude_level <= max_amplitude_level;
                            current_state <= s_DECAY;
                        end if;

                    when s_DECAY =>
                        if (note_off_latch = '1' or note_off = '1') then
                            -- early release
                            current_state <= s_RELEASE;
                        elsif (resize(amplitude_level, 17) > resize(sustain_level_internal, 17) + resize(decay_level_per_cycle_internal, 17)) then
                            -- the resize is needed to avoid overflow-related bugs
                            -- decreasing amplitude until sustain level
                            amplitude_level <= amplitude_level - decay_level_per_cycle_internal;
                        else
                            -- reached sustain level
                            amplitude_level <= sustain_level_internal;
                            current_state <= s_SUSTAIN;
                        end if;

                    when s_SUSTAIN =>
                        if (note_off_latch = '1' or note_off = '1') then
                            current_state <= s_RELEASE;
                        end if;

                    when s_RELEASE =>
                        if (note_on_latch = '1' or note_on = '1') then
                            current_state <= s_START;
                        elsif (amplitude_level > min_amplitude_level + release_level_per_cycle_internal) then
                            amplitude_level <= amplitude_level - release_level_per_cycle_internal;
                        else
                            amplitude_level <= min_amplitude_level;
                            current_state <= s_IDLE;
                        end if;
                end case;

                -- clear latches; the case statement above reads the
                -- pre-tick values so any pulse that arrived this same
                -- cycle is still captured via the direct note_on/note_off
                -- check inside the case
                note_on_latch  <= '0';
                note_off_latch <= '0';
            end if;
        end if;
    end process;
    
    -- transforming amplitude to signed and multiplying the original waveform
    waveform_internal <= signed('0' & std_logic_vector(amplitude_level)) * signed(waveform_in);
    -- output signal
    waveform_out <= std_logic_vector(waveform_internal(31 downto 16));

end architecture Behavioral;