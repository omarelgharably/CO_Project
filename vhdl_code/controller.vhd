library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity controller is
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
end controller;

architecture structural of controller is

    component maindec is
        port (
            op       : in  std_logic_vector(5 downto 0);
            regwrite : out std_logic;
            regdst   : out std_logic;
            alusrc   : out std_logic;
            branch   : out std_logic;
            memwrite : out std_logic;
            memtoreg : out std_logic;
            jump     : out std_logic;
            aluop    : out std_logic_vector(1 downto 0);
            btype    : out std_logic_vector(2 downto 0);
            jtype    : out std_logic_vector(1 downto 0);
            link     : out std_logic
        );
    end component;

    component aludec is
        port (
            funct      : in  std_logic_vector(5 downto 0);
            aluop      : in  std_logic_vector(1 downto 0);
            alucontrol : out std_logic_vector(3 downto 0)
        );
    end component;

    signal aluop : std_logic_vector(1 downto 0);

begin

    md: maindec
        port map (
            op       => op,
            regwrite => regwrite,
            regdst   => regdst,
            alusrc   => alusrc,
            branch   => branch,
            memwrite => memwrite,
            memtoreg => memtoreg,
            jump     => jump,
            aluop    => aluop,
            btype    => btype,
            jtype    => jtype,
            link     => link
        );

    ad: aludec
        port map (
            funct      => funct,
            aluop      => aluop,
            alucontrol => alucontrol
        );

end structural;
