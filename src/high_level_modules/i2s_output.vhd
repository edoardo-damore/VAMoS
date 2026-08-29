----------------------------------------------------------------------------------
-- Company:
-- Engineer:
--
-- Create Date: 08/19/2026 05:45:55 PM
-- Design Name: VAMoS
-- Module Name: I2SOutput - Behavioral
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

use work.i2s_pkg.i2s_transmitter;

entity I2SOutput is
    port (
        clock: in std_logic;
        reset: in std_logic;
        audio_in: in std_logic_vector(15 downto 0);
        sample_req: out std_logic;
        i2s_bclk: out std_logic;
        i2s_lrclk: out std_logic;
        i2s_sdata: out std_logic
    );
end I2SOutput;

architecture Behavioral of I2SOutput is
begin

    i2s_inst: i2s_transmitter
        generic map (
            DATA_WIDTH => 16
        )
        port map (
            clk => clock,
            reset => reset,
            data_in => audio_in,
            i2s_bclk => i2s_bclk,
            i2s_lrclk => i2s_lrclk,
            i2s_sdata => i2s_sdata,
            sample_req => sample_req
        );

end architecture Behavioral;
