----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08/19/2026 05:45:55 PM
-- Design Name: 
-- Module Name: MIDIParser - Behavioral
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

entity MIDIParser is
    port (
        clock: in std_logic;
        -- uart inputs
        byte_in: in std_logic_vector(7 downto 0);
        byte_is_valid: in std_logic;
        -- outputs
        note_on: out std_logic;
        note_off: out std_logic;
        note_number: out std_logic_vector(6 downto 0);
        velocity: out std_logic_vector(6 downto 0)
    );
end MIDIParser;

architecture Behavioral of MIDIParser is
    -- state is the expected byte_in classification
    type StateType is (s_STATUS_OR_NOTE, s_NOTE, s_VELOCITY);
    signal current_state: StateType := s_STATUS_OR_NOTE;
    -- internal signals
    signal note_reg: std_logic_vector(6 downto 0) := (others => '0');
    signal note_on_internal: std_logic := '0';
    signal note_off_internal: std_logic := '0';
begin

    process (clock)
    begin
        if (rising_edge(clock)) then
            note_on <= '0';
            note_off <= '0';
            if (byte_is_valid = '1') then
                case current_state is 
                    when s_STATUS_OR_NOTE =>
                        if (byte_in(7) = '1') then
                            -- status byte
                            if (byte_in(7 downto 4) = x"8") then
                                -- note_off signal
                                current_state <= s_NOTE;
                                note_on_internal <= '0';
                                note_off_internal <= '1';
                            elsif (byte_in(7 downto 4) = x"9") then
                                -- note_on signal
                                current_state <= s_NOTE;
                                note_on_internal <= '1';
                                note_off_internal <= '0';
                            else
                                -- other status (ignored)
                                current_state <= s_STATUS_OR_NOTE;
                                note_on_internal <= '0';
                                note_off_internal <= '0';
                            end if;
                        else
                            -- data byte
                            -- it could happen that the status byte is omitted
                            -- this is for that edge case
                            note_reg <= byte_in(6 downto 0);
                            current_state <= s_VELOCITY;
                        end if;
                        
                    when s_NOTE =>
                        if (byte_in(7) = '0') then
                            note_reg <= byte_in(6 downto 0);
                            current_state <= s_VELOCITY;
                        end if;

                    when s_VELOCITY =>
                        if (byte_in(7) = '0') then
                            current_state <= s_STATUS_OR_NOTE;
                            -- update all outputs
                            if (byte_in = x"00") then
                                -- generally velocity = 0 means note_off
                                note_on <= '0';
                                note_off <= '1';
                            else
                                note_on <= note_on_internal;
                                note_off <= note_off_internal;
                            end if;
                            note_number <= note_reg;
                            velocity <= byte_in(6 downto 0);
                        end if;
                end case;
            end if;
        end if;
    end process;

end architecture Behavioral;
