library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity registerfile is
    port (
        clk        : in  std_logic;
        write_ena  : in  std_logic;
        read_sel1  : in  std_logic_vector(4 downto 0);
        read_sel2  : in  std_logic_vector(4 downto 0);
        write_sel  : in  std_logic_vector(4 downto 0);
        write_data : in  std_logic_vector(31 downto 0);
        data1      : out std_logic_vector(31 downto 0);
        data2      : out std_logic_vector(31 downto 0)
    );
end registerfile;

architecture behavioral of registerfile is
    type reg_array is array (0 to 31) of std_logic_vector(31 downto 0);
    signal regs : reg_array := (others => (others => '0'));
begin

    process (clk)
    begin
        if rising_edge(clk) then
            if write_ena = '1' and write_sel /= "00000" then
                regs(to_integer(unsigned(write_sel))) <= write_data;
            end if;
        end if;
    end process;

    data1 <= regs(to_integer(unsigned(read_sel1)));
    data2 <= regs(to_integer(unsigned(read_sel2)));

end behavioral;