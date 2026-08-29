----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08/19/2026 05:45:55 PM
-- Design Name: 
-- Module Name: UARTReceiver - Behavioral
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

use work.uart_pkg.CYCLES_PER_BIT;

entity UARTReceiver is
    port (
        clock: in std_logic;
        rx: in std_logic;
        data: out std_logic_vector(7 downto 0);
        is_valid: out std_logic
    );
end UARTReceiver;

architecture Behavioral of UARTReceiver is
    -- state based on input bit classification
    type StateType is (s_IDLE, s_START, s_RECEIVE, s_STOP);
    signal current_state: StateType := s_IDLE;
    -- signals for ff to avoid metastability
    signal rx_sync0, rx_sync1 : std_logic := '1';
    -- internal signals for outputs
    signal received_byte: std_logic_vector(7 downto 0) := (others => '0');
    signal is_valid_internal: std_logic := '0';
    -- counters
    signal count: integer := 0;
    signal bit_number: integer := 0;
begin
    

    process(clock)
    begin
        if (rising_edge(clock)) then
            -- ff
            rx_sync0 <= rx;
            rx_sync1 <= rx_sync0;

            case current_state is
                when s_IDLE =>
                    is_valid_internal <= '0';
                    received_byte <= (others => '0');
                    -- detect falling edge of the start bit
                    if (rx_sync1 = '0') then
                        current_state <= s_START;
                    end if;

                when s_START =>
                    if (count < CYCLES_PER_BIT / 2 - 1) then
                        count <= count + 1;
                    else
                        count <= 0;
                        -- if at half bit the start bit is not '0'
                        -- then we probably sampled a glitch
                        -- so we restart, otherwise we start to sample
                        if (rx_sync1 = '0') then
                            current_state <= s_RECEIVE;
                        else
                            current_state <= s_IDLE;
                        end if;
                    end if;

                when s_RECEIVE =>
                    if (count < CYCLES_PER_BIT - 1) then
                        count <= count + 1;
                    else
                        count <= 0;
                        received_byte(bit_number) <= rx_sync1;
                        if (bit_number < 7) then
                            bit_number <= bit_number + 1;
                        else
                            current_state <= s_STOP;
                            bit_number <= 0;
                        end if;
                    end if;

                when s_STOP =>
                    if (count < CYCLES_PER_BIT - 1) then
                        count <= count + 1;
                    else
                        count <= 0;
                        current_state <= s_IDLE;
                        if (rx_sync1 = '1') then
                            is_valid_internal <= '1';
                        end if;
                    end if;
            end case;
        end if;
    end process;
    
    -- outputs
    data <= received_byte;
    is_valid <= is_valid_internal;

end architecture Behavioral;