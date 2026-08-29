----------------------------------------------------------------------------------
-- Company:
-- Engineer:
--
-- Create Date: 08/19/2026 05:45:55 PM
-- Design Name: VAMoS
-- Module Name: MIDIInput - Behavioral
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

use work.uart_pkg.UARTReceiver;
use work.midi_pkg.MIDIParser;

entity MIDIInput is
    port (
        clock: in std_logic;
        rx: in std_logic;
        note_on: out std_logic;
        note_off: out std_logic;
        note_number: out std_logic_vector(6 downto 0);
        velocity: out std_logic_vector(6 downto 0)
    );
end MIDIInput;

architecture Behavioral of MIDIInput is
    signal uart_data: std_logic_vector(7 downto 0);
    signal uart_valid: std_logic;
begin

    uart_inst: UARTReceiver
        port map (
            clock => clock,
            rx => rx,
            data => uart_data,
            is_valid => uart_valid
        );

    midi_inst: MIDIParser
        port map (
            clock => clock,
            byte_in => uart_data,
            byte_is_valid => uart_valid,
            note_on => note_on,
            note_off => note_off,
            note_number => note_number,
            velocity => velocity
        );

end architecture Behavioral;
