library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity imem is
    port (
        a  : in  std_logic_vector(5 downto 0);
        rd : out std_logic_vector(31 downto 0)
    );
end imem;

architecture behavioral of imem is
    type rom_type is array (0 to 63) of std_logic_vector(31 downto 0);
    constant rom : rom_type := (
        0      => x"20020005",
        1      => x"2003000c",
        2      => x"2067fff7",
        3      => x"00e22025",
        4      => x"00642824",
        5      => x"00a42820",
        6      => x"10a7000a",
        7      => x"0064202a",
        8      => x"10800001",
        9      => x"20050000",
        10     => x"00e2202a",
        11     => x"00853820",
        12     => x"00e23822",
        13     => x"ac670044",
        14     => x"8c020050",
        15     => x"08000011",
        16     => x"20020001",
        17     => x"ac020054",
        others => x"00000000"
    );
begin

    rd <= rom(to_integer(unsigned(a)));

end behavioral;
