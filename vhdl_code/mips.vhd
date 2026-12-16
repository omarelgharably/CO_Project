library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mips is
    port (
        clk       : in  std_logic;
        reset     : in  std_logic;
        instr     : in  std_logic_vector(31 downto 0);
        readdata  : in  std_logic_vector(31 downto 0);
        memwrite  : out std_logic;
        pc        : out std_logic_vector(31 downto 0);
        aluout    : out std_logic_vector(31 downto 0);
        writedata : out std_logic_vector(31 downto 0)
    );
end mips;

architecture structural of mips is

    component controller is
        port (
            op         : in  std_logic_vector(5 downto 0);
            funct      : in  std_logic_vector(5 downto 0);
            regwrite   : out std_logic;
            regdst     : out std_logic;
            alusrc     : out std_logic;
            branch     : out std_logic;
            memwrite   : out std_logic;
            memtoreg   : out std_logic;
            jump       : out std_logic;
            alucontrol : out std_logic_vector(3 downto 0);
            btype      : out std_logic_vector(2 downto 0);
            jtype      : out std_logic_vector(1 downto 0);
            link       : out std_logic
        );
    end component;

    component datapath is
        port (
            clk        : in  std_logic;
            reset      : in  std_logic;
            regwrite   : in  std_logic;
            regdst     : in  std_logic;
            alusrc     : in  std_logic;
            branch     : in  std_logic;
            memtoreg   : in  std_logic;
            jump       : in  std_logic;
            btype      : in  std_logic_vector(2 downto 0);
            jtype      : in  std_logic_vector(1 downto 0);
            link       : in  std_logic;
            alucontrol : in  std_logic_vector(3 downto 0);
            instr      : in  std_logic_vector(31 downto 0);
            readdata   : in  std_logic_vector(31 downto 0);
            zero       : out std_logic;
            pc         : out std_logic_vector(31 downto 0);
            aluout     : out std_logic_vector(31 downto 0);
            writedata  : out std_logic_vector(31 downto 0)
        );
    end component;

    signal regwrite   : std_logic;
    signal regdst     : std_logic;
    signal alusrc     : std_logic;
    signal branch     : std_logic;
    signal memtoreg   : std_logic;
    signal jump       : std_logic;
    signal btype      : std_logic_vector(2 downto 0);
    signal jtype      : std_logic_vector(1 downto 0);
    signal link       : std_logic;
    signal alucontrol : std_logic_vector(3 downto 0);
    signal zero       : std_logic;

begin

    c: controller
        port map (
            op         => instr(31 downto 26),
            funct      => instr(5 downto 0),
            regwrite   => regwrite,
            regdst     => regdst,
            alusrc     => alusrc,
            branch     => branch,
            memwrite   => memwrite,
            memtoreg   => memtoreg,
            jump       => jump,
            alucontrol => alucontrol,
            btype      => btype,
            jtype      => jtype,
            link       => link
        );

    dp: datapath
        port map (
            clk        => clk,
            reset      => reset,
            regwrite   => regwrite,
            regdst     => regdst,
            alusrc     => alusrc,
            branch     => branch,
            memtoreg   => memtoreg,
            jump       => jump,
            btype      => btype,
            jtype      => jtype,
            link       => link,
            alucontrol => alucontrol,
            instr      => instr,
            readdata   => readdata,
            zero       => zero,
            pc         => pc,
            aluout     => aluout,
            writedata  => writedata
        );

end structural;
