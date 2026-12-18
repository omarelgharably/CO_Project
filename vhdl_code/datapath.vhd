library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity datapath is
    port (
        clk        : in  std_logic;
        reset      : in  std_logic;
        regwrite   : in  std_logic;
        regdst     : in  std_logic;
        alusrc     : in  std_logic;
        branch     : in  std_logic;
        memtoreg   : in  std_logic;
        jump       : in  std_logic;
        alucontrol : in  std_logic_vector(3 downto 0);
        instr      : in  std_logic_vector(31 downto 0);
        readdata   : in  std_logic_vector(31 downto 0);
        zero       : out std_logic;
        pc         : out std_logic_vector(31 downto 0);
        aluout     : out std_logic_vector(31 downto 0);
        writedata  : out std_logic_vector(31 downto 0)
    );
end datapath;

architecture rtl of datapath is

    component registerfile is
        port (
            read_sel1  : in  std_logic_vector(4 downto 0);
            read_sel2  : in  std_logic_vector(4 downto 0);
            write_sel  : in  std_logic_vector(4 downto 0);
            write_ena  : in  std_logic;
            clk        : in  std_logic;
            write_data : in  std_logic_vector(31 downto 0);
            data1      : out std_logic_vector(31 downto 0);
            data2      : out std_logic_vector(31 downto 0)
        );
    end component;

    component alu is
        port (
            data1   : in  std_logic_vector(31 downto 0);
            data2   : in  std_logic_vector(31 downto 0);
            aluop   : in  std_logic_vector(3 downto 0);
            dataout : out std_logic_vector(31 downto 0);
            zflag   : out std_logic
        );
    end component;

    component Mux2 is
        generic (
            n : integer := 8
        );
        port (
            I0, I1 : in  std_logic_vector(n-1 downto 0);
            S      : in  std_logic;
            y      : out std_logic_vector(n-1 downto 0)
        );
    end component;

    component signext is
        port (
            a : in  std_logic_vector(15 downto 0);
            y : out std_logic_vector(31 downto 0)
        );
    end component;

    component adder is
        port (
            a : in  std_logic_vector(31 downto 0);
            b : in  std_logic_vector(31 downto 0);
            y : out std_logic_vector(31 downto 0)
        );
    end component;

    component sl2 is
        port (
            a : in  std_logic_vector(31 downto 0);
            y : out std_logic_vector(31 downto 0)
        );
    end component;

    component flopr is
        generic (
            n : NATURAL := 32
        );
        port (
            clk, reset : in  std_logic;
            d          : in  std_logic_vector(n-1 downto 0);
            q          : out std_logic_vector(n-1 downto 0)
        );
    end component;

    signal srca      : std_logic_vector(31 downto 0);
    signal rfdata2   : std_logic_vector(31 downto 0);
    signal aluresult : std_logic_vector(31 downto 0);
    signal zeroflag  : std_logic;

    signal writereg  : std_logic_vector(4 downto 0);
    signal signimm   : std_logic_vector(31 downto 0);
    signal srcb      : std_logic_vector(31 downto 0);
    signal result    : std_logic_vector(31 downto 0);

    signal pcreg     : std_logic_vector(31 downto 0);
    signal pcplus4   : std_logic_vector(31 downto 0);
    signal signimmsh : std_logic_vector(31 downto 0);
    signal pcbranch  : std_logic_vector(31 downto 0);
    signal pcsrc     : std_logic;
    signal pcjump    : std_logic_vector(31 downto 0);
    signal pcnextbr  : std_logic_vector(31 downto 0);
    signal pcnext    : std_logic_vector(31 downto 0);

begin

    rf: registerfile
        port map (
            clk        => clk,
            write_ena  => regwrite,
            read_sel1  => instr(25 downto 21),
            read_sel2  => instr(20 downto 16),
            write_sel  => writereg,
            write_data => result,
            data1      => srca,
            data2      => rfdata2
        );

    u_alu: alu
        port map (
            data1   => srca,
            data2   => srcb,
            aluop   => alucontrol,
            dataout => aluresult,
            zflag   => zeroflag
        );

    zero      <= zeroflag;
    pc        <= pcreg;
    aluout    <= aluresult;
    writedata <= rfdata2;

    wrmux: Mux2
        generic map (
            n => 5
        )
        port map (
            I0 => instr(20 downto 16),
            I1 => instr(15 downto 11),
            S  => regdst,
            y  => writereg
        );

    se: signext
        port map (
            a => instr(15 downto 0),
            y => signimm
        );

    srcbmux: Mux2
        generic map (
            n => 32
        )
        port map (
            I0 => rfdata2,
            I1 => signimm,
            S  => alusrc,
            y  => srcb
        );

    resmux: Mux2
        generic map (
            n => 32
        )
        port map (
            I0 => aluresult,
            I1 => readdata,
            S  => memtoreg,
            y  => result
        );

    pcreg_ff: flopr
        port map (
            clk   => clk,
            reset => reset,
            d     => pcnext,
            q     => pcreg
        );

    pcadd4: adder
        port map (
            a => pcreg,
            b => x"00000004",
            y => pcplus4
        );

    immsh: sl2
        port map (
            a => signimm,
            y => signimmsh
        );

    pcaddbr: adder
        port map (
            a => pcplus4,
            b => signimmsh,
            y => pcbranch
        );

    pcsrc <= branch and zeroflag;

    pcbrmux: Mux2
        generic map (
            n => 32
        )
        port map (
            I0 => pcplus4,
            I1 => pcbranch,
            S  => pcsrc,
            y  => pcnextbr
        );

    pcjump <= pcplus4(31 downto 28) & instr(25 downto 0) & "00";

    pcmux: Mux2
        generic map (
            n => 32
        )
        port map (
            I0 => pcnextbr,
            I1 => pcjump,
            S  => jump,
            y  => pcnext
        );

end rtl;
