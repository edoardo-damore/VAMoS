----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08/19/2026 05:45:55 PM
-- Design Name: 
-- Module Name: 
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

package uart_pkg is
    -- unified baud rate for MIDI RX and audio TX: 100 MHz / 2 Mbaud = 50
    -- revert to 3200 (31250 baud) when switching back to hardware MIDI + PCM5102A
    constant CYCLES_PER_BIT: integer := 50;

    component UARTTransmitter is
        port (
            clock      : in  std_logic;
            sample_req : in  std_logic;
            data_in    : in  std_logic_vector(15 downto 0);
            tx         : out std_logic
        );
    end component UARTTransmitter;

    component UARTReceiver is
        port (
            clock: in std_logic;
            rx: in std_logic;
            data: out std_logic_vector(7 downto 0);
            is_valid: out std_logic
        );
    end component UARTReceiver;
end package;