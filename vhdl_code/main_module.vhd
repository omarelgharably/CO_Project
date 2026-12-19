library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity main_module is
    port (
        CLK       : in  std_logic;
        RST       : in  std_logic;
        writedata : out std_logic_vector(31 downto 0);
        dataadr   : out std_logic_vector(31 downto 0);
        memwrite  : out std_logic
    );
end main_module;

architecture structural of main_module is

    component mips is
        port (
            clk       : in  std_logic;
            reset     : in  std_logic;
            instr     : in  std_logic_vector(31 downto 0);
            readdata  : in  std_logic_vector(31 downto 0);
            memwrite  : out std_logic;
            memread   : out std_logic;
            pc        : out std_logic_vector(31 downto 0);
            aluout    : out std_logic_vector(31 downto 0);
            writedata : out std_logic_vector(31 downto 0)
        );
    end component;

    component imem is
        port (
            a  : in  std_logic_vector(5 downto 0);
            rd : out std_logic_vector(31 downto 0)
        );
    end component;

    component dmem is
        port (
            clk : in  std_logic;
            we  : in  std_logic;
            re  : in  std_logic;
            a   : in  std_logic_vector(31 downto 0);
            wd  : in  std_logic_vector(31 downto 0);
            rd  : out std_logic_vector(31 downto 0)
        );
    end component;

    signal pc       : std_logic_vector(31 downto 0);
    signal instr    : std_logic_vector(31 downto 0);
    signal readdata : std_logic_vector(31 downto 0);
    signal aluout   : std_logic_vector(31 downto 0);
    signal wdata    : std_logic_vector(31 downto 0);
    signal mwrite   : std_logic;
    signal mread    : std_logic;

begin

    cpu: mips
        port map (
            clk       => CLK,
            reset     => RST,
            instr     => instr,
            readdata  => readdata,
            memwrite  => mwrite,
            memread   => mread,
            pc        => pc,
            aluout    => aluout,
            writedata => wdata
        );

    im: imem
        port map (
            a  => pc(7 downto 2),
            rd => instr
        );

    dm: dmem
        port map (
            clk => CLK,
            we  => mwrite,
            re  => mread,
            a   => aluout,
            wd  => wdata,
            rd  => readdata
        );

    writedata <= wdata;
    dataadr   <= aluout;
    memwrite  <= mwrite;

end structural;
