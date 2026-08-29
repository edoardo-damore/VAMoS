----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08/17/2026 07:06:11 PM
-- Design Name: 
-- Module Name: i2s_transmitter - Behavioral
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


-- this is taken and adapted from:
-- https://www.hackster.io/Kampino/playing-audio-with-an-fpga-d2bc85


entity i2s_transmitter is
    generic (
        DATA_WIDTH : integer := 16
    );
    port (
        clk         : in std_logic; 
        reset       : in std_logic;
        data_in     : in std_logic_vector(DATA_WIDTH - 1 downto 0);
        
        i2s_bclk    : out std_logic;
        i2s_lrclk   : out std_logic;
        i2s_sdata   : out std_logic;
        sample_req  : out std_logic
    );
end i2s_transmitter;

architecture Behavioral of i2s_transmitter is
    signal bclk_div   : unsigned(3 downto 0) := (others => '0');
    signal bit_cnt    : unsigned(5 downto 0) := (others => '0');
    signal bclk_reg   : std_logic := '0';
    signal lrclk_reg  : std_logic := '0';
    signal shift_reg  : std_logic_vector(DATA_WIDTH - 1 downto 0) := (others => '0');
begin
    i2s_bclk <= bclk_reg;
    i2s_lrclk <= lrclk_reg;

    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                bclk_div <= (others => '0');
                bit_cnt <= (others => '0');
                bclk_reg <= '0';
                lrclk_reg <= '0';
                sample_req <= '0';
            else
                sample_req <= '0'; -- default pulse state
                
                -- Clock divider for BCLK (100 MHz / 16 / 2 = 3.125 MHz)
                bclk_div <= bclk_div + 1;
                if bclk_div = "1111" then
                    bclk_reg <= not bclk_reg;
                    
                    -- On the falling edge of BCLK, we shift data
                    if bclk_reg = '1' then 
                        bit_cnt <= bit_cnt + 1;
                        
                        -- Toggle LRCLK every 32 BCLKs
                        if bit_cnt(4 downto 0) = "11111" then
                            lrclk_reg <= not lrclk_reg;
                        end if;
                        
                        -- Load data at the start of the frame (LRCLK transition)
                        if bit_cnt(4 downto 0) = "11111" then
                            shift_reg <= data_in;
                            -- Request new sample for the next frame
                            if lrclk_reg = '1' then
                                sample_req <= '1';
                            end if;
                        else
                            -- Shift out MSB first
                            shift_reg <= shift_reg(DATA_WIDTH - 2 downto 0) & '0';
                        end if;
                    end if;
                end if;
            end if;
        end if;
    end process;
    
    i2s_sdata <= shift_reg(DATA_WIDTH - 1);
    
end Behavioral;