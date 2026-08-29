----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08/21/2026 05:30:23 PM
-- Design Name: 
-- Module Name: i2s_pkg - Behavioral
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

package i2s_pkg is
    component i2s_transmitter is
        generic (
            DATA_WIDTH : integer := 16
        );
        port (
            clk         : in std_logic;  -- 100 MHz system clock
            reset       : in std_logic;
            data_in     : in std_logic_vector(DATA_WIDTH - 1 downto 0);
            
            -- I2S Interface
            i2s_bclk    : out std_logic;
            i2s_lrclk   : out std_logic;
            i2s_sdata   : out std_logic;
            
            -- Enable signal to drive the NCO at the sample rate
            sample_req  : out std_logic
        );
    end component i2s_transmitter;
end package i2s_pkg;