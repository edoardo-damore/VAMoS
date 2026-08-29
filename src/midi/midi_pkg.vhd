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

package midi_pkg is
    
    component MIDIParser is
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
    end component MIDIParser;

    -- the lut has been generated with a python script (note_lut_generator.py)
    -- it associates each midi note to the corresponding phase_update
    type PhaseArray is array (0 to 127) of std_logic_vector(31 downto 0);

    constant NOTE_PHASE_LUT : PhaseArray := (
          0 => x"000AF92F",
          1 => x"000BA03A",
          2 => x"000C5134",
          3 => x"000D0CB3",
          4 => x"000DD359",
          5 => x"000EA5CF",
          6 => x"000F84C9",
          7 => x"00107105",
          8 => x"00116B4D",
          9 => x"00127477",
         10 => x"00138D65",
         11 => x"0014B708",
         12 => x"0015F25E",
         13 => x"00174074",
         14 => x"0018A267",
         15 => x"001A1967",
         16 => x"001BA6B3",
         17 => x"001D4B9F",
         18 => x"001F0992",
         19 => x"0020E20A",
         20 => x"0022D69A",
         21 => x"0024E8EE",
         22 => x"00271ACA",
         23 => x"00296E10",
         24 => x"002BE4BC",
         25 => x"002E80E7",
         26 => x"003144CE",
         27 => x"003432CD",
         28 => x"00374D65",
         29 => x"003A973D",
         30 => x"003E1324",
         31 => x"0041C413",
         32 => x"0045AD33",
         33 => x"0049D1DB",
         34 => x"004E3595",
         35 => x"0052DC20",
         36 => x"0057C977",
         37 => x"005D01CF",
         38 => x"0062899D",
         39 => x"0068659B",
         40 => x"006E9ACB",
         41 => x"00752E7A",
         42 => x"007C2647",
         43 => x"00838827",
         44 => x"008B5A67",
         45 => x"0093A3B6",
         46 => x"009C6B2A",
         47 => x"00A5B841",
         48 => x"00AF92EE",
         49 => x"00BA039D",
         50 => x"00C51339",
         51 => x"00D0CB35",
         52 => x"00DD3595",
         53 => x"00EA5CF4",
         54 => x"00F84C8F",
         55 => x"0107104E",
         56 => x"0116B4CE",
         57 => x"0127476D",
         58 => x"0138D653",
         59 => x"014B7081",
         60 => x"015F25DC",
         61 => x"0174073A",
         62 => x"018A2672",
         63 => x"01A1966B",
         64 => x"01BA6B2B",
         65 => x"01D4B9E8",
         66 => x"01F0991E",
         67 => x"020E209B",
         68 => x"022D699C",
         69 => x"024E8ED9",
         70 => x"0271ACA6",
         71 => x"0296E103",
         72 => x"02BE4BB8",
         73 => x"02E80E74",
         74 => x"03144CE4",
         75 => x"03432CD6",
         76 => x"0374D655",
         77 => x"03A973D0",
         78 => x"03E1323B",
         79 => x"041C4136",
         80 => x"045AD337",
         81 => x"049D1DB3",
         82 => x"04E3594C",
         83 => x"052DC205",
         84 => x"057C9770",
         85 => x"05D01CE8",
         86 => x"062899C9",
         87 => x"068659AC",
         88 => x"06E9ACAA",
         89 => x"0752E7A0",
         90 => x"07C26476",
         91 => x"0838826D",
         92 => x"08B5A66E",
         93 => x"093A3B65",
         94 => x"09C6B298",
         95 => x"0A5B840A",
         96 => x"0AF92EE1",
         97 => x"0BA039D0",
         98 => x"0C513391",
         99 => x"0D0CB357",
        100 => x"0DD35954",
        101 => x"0EA5CF41",
        102 => x"0F84C8ED",
        103 => x"107104DA",
        104 => x"116B4CDC",
        105 => x"127476CA",
        106 => x"138D6531",
        107 => x"14B70815",
        108 => x"15F25DC1",
        109 => x"174073A1",
        110 => x"18A26723",
        111 => x"1A1966AE",
        112 => x"1BA6B2A9",
        113 => x"1D4B9E82",
        114 => x"1F0991DA",
        115 => x"20E209B3",
        116 => x"22D699B8",
        117 => x"24E8ED95",
        118 => x"271ACA62",
        119 => x"296E102A",
        120 => x"2BE4BB83",
        121 => x"2E80E742",
        122 => x"3144CE45",
        123 => x"3432CD5D",
        124 => x"374D6551",
        125 => x"3A973D03",
        126 => x"3E1323B3",
        127 => x"41C41366"
    );
end package;