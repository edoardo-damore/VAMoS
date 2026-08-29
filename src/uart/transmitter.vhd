library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

use work.uart_pkg.CYCLES_PER_BIT;

entity UARTTransmitter is
    port (
        clock      : in  std_logic;
        sample_req : in  std_logic;
        data_in    : in  std_logic_vector(15 downto 0);
        tx         : out std_logic
    );
end UARTTransmitter;

architecture Behavioral of UARTTransmitter is
    type StateType is (s_IDLE, s_START, s_DATA, s_STOP);
    signal current_state : StateType := s_IDLE;
    signal count         : integer range 0 to CYCLES_PER_BIT - 1 := 0;
    signal bit_idx       : integer range 0 to 7 := 0;
    signal shift_reg     : std_logic_vector(7 downto 0) := (others => '1');
    signal low_byte_reg  : std_logic_vector(7 downto 0) := (others => '0');
    signal sending_high  : std_logic := '1';
begin

    -- idle and stop = '1', start bit = '0', data = LSB of shift register
    tx <= '0'          when current_state = s_START else
          shift_reg(0) when current_state = s_DATA  else
          '1';

    process(clock)
    begin
        if rising_edge(clock) then
            case current_state is

                when s_IDLE =>
                    if sample_req = '1' then
                        shift_reg     <= data_in(15 downto 8);  -- high byte first
                        low_byte_reg  <= data_in(7 downto 0);
                        sending_high  <= '1';
                        count         <= 0;
                        current_state <= s_START;
                    end if;

                when s_START =>
                    if count < CYCLES_PER_BIT - 1 then
                        count <= count + 1;
                    else
                        count         <= 0;
                        bit_idx       <= 0;
                        current_state <= s_DATA;
                    end if;

                when s_DATA =>
                    if count < CYCLES_PER_BIT - 1 then
                        count <= count + 1;
                    else
                        count     <= 0;
                        shift_reg <= '1' & shift_reg(7 downto 1);  -- shift LSB-first, fill with 1
                        if bit_idx < 7 then
                            bit_idx <= bit_idx + 1;
                        else
                            current_state <= s_STOP;
                        end if;
                    end if;

                when s_STOP =>
                    if count < CYCLES_PER_BIT - 1 then
                        count <= count + 1;
                    else
                        count <= 0;
                        if sending_high = '1' then
                            shift_reg     <= low_byte_reg;
                            sending_high  <= '0';
                            current_state <= s_START;   -- immediately start low byte
                        else
                            current_state <= s_IDLE;
                        end if;
                    end if;

            end case;
        end if;
    end process;

end architecture Behavioral;
