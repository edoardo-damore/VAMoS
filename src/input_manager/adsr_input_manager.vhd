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

use work.input_manager_pkg.Debouncer;

entity ADSRInputManager is
    port (
        clock: in std_logic;
        -- attack
        attack_up: in std_logic;
        attack_down: in std_logic;
        -- decay
        decay_up: in std_logic;
        decay_down: in std_logic;
        -- sustain
        sustain_up: in std_logic;
        sustain_down: in std_logic;
        -- release
        release_up: in std_logic;
        release_down: in std_logic;
        -- parameters
        attack_level: out unsigned(15 downto 0);
        decay_level: out unsigned(15 downto 0);
        sustain_level: out unsigned(15 downto 0);
        release_level: out unsigned(15 downto 0)
    );
end ADSRInputManager;

architecture Behavioral of ADSRInputManager is

    -- debounced 1-cycle pulses from each button
    signal attack_up_pulse: std_logic;
    signal attack_down_pulse: std_logic;
    signal decay_up_pulse: std_logic;
    signal decay_down_pulse: std_logic;
    signal sustain_up_pulse: std_logic;
    signal sustain_down_pulse: std_logic;
    signal release_up_pulse: std_logic;
    signal release_down_pulse: std_logic;

    -- parameter registers, initial values match top.vhd defaults
    signal attack_reg: unsigned(15 downto 0) := to_unsigned(134, 16); -- ~10 ms
    signal decay_reg: unsigned(15 downto 0) := to_unsigned(27, 16); -- ~50 ms
    signal sustain_reg: unsigned(15 downto 0) := to_unsigned(49151, 16); -- 75 %
    signal release_reg: unsigned(15 downto 0) := to_unsigned(7, 16); -- ~200 ms

begin

    -- 8 debouncer instances (one per button)
    db_attack_up: Debouncer 
        port map (
            clock => clock, 
            input_signal => attack_up, 
            pulse_out => attack_up_pulse
        );
    db_attack_down: Debouncer 
        port map (
            clock => clock, 
            input_signal => attack_down, 
            pulse_out => attack_down_pulse
        );
    db_decay_up: Debouncer 
        port map (
            clock => clock, 
            input_signal => decay_up, 
            pulse_out => decay_up_pulse
        );
    db_decay_down: Debouncer 
        port map (
            clock => clock, 
            input_signal => decay_down, 
            pulse_out => decay_down_pulse
        );
    db_sustain_up: Debouncer 
        port map (
            clock => clock, 
            input_signal => sustain_up, 
            pulse_out => sustain_up_pulse
        );
    db_sustain_down: Debouncer 
        port map (
            clock => clock, 
            input_signal => sustain_down, 
            pulse_out => sustain_down_pulse
        );
    db_release_up: Debouncer 
        port map (
            clock => clock, 
            input_signal => release_up, 
            pulse_out => release_up_pulse
        );
    db_release_down: Debouncer 
        port map (
            clock => clock, 
            input_signal => release_down, 
            pulse_out => release_down_pulse
        );

    process(clock)
    begin
        if rising_edge(clock) then

            -- attack
            if attack_up_pulse = '1' then
                if attack_reg(15) = '0' then
                    attack_reg <= shift_left(attack_reg, 1);
                else
                    attack_reg <= (others => '1');
                end if;
            elsif attack_down_pulse = '1' then
                if attack_reg > 1 then
                    attack_reg <= shift_right(attack_reg, 1);
                end if;
            end if;

            -- decay
            if decay_up_pulse = '1' then
                if decay_reg(15) = '0' then
                    decay_reg <= shift_left(decay_reg, 1);
                else
                    decay_reg <= (others => '1');
                end if;
            elsif decay_down_pulse = '1' then
                if decay_reg > 1 then
                    decay_reg <= shift_right(decay_reg, 1);
                end if;
            end if;

            -- sustain
            if sustain_up_pulse = '1' then
                if sustain_reg(15) = '0' then
                    sustain_reg <= shift_left(sustain_reg, 1);
                else
                    sustain_reg <= (others => '1');
                end if;
            elsif sustain_down_pulse = '1' then
                sustain_reg <= shift_right(sustain_reg, 1);
            end if;

            -- release
            if release_up_pulse = '1' then
                if release_reg(15) = '0' then
                    release_reg <= shift_left(release_reg, 1);
                else
                    release_reg <= (others => '1');
                end if;
            elsif release_down_pulse = '1' then
                if release_reg > 1 then
                    release_reg <= shift_right(release_reg, 1);
                end if;
            end if;

        end if;
    end process;

    attack_level <= attack_reg;
    decay_level <= decay_reg;
    sustain_level <= sustain_reg;
    release_level <= release_reg;

end architecture Behavioral;