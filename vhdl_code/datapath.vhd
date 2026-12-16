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

    component mux2 is
        generic (
            width : integer := 32
        );
        port (
            d0 : in  std_logic_vector(width-1 downto 0);
            d1 : in  std_logic_vector(width-1 downto 0);
            s  : in  std_logic;
            y  : out std_logic_vector(width-1 downto 0)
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

    component pc_comp is
        generic (
            width : integer := 32
        );
        port (
            clk   : in  std_logic;
            reset : in  std_logic;
            d     : in  std_logic_vector(width-1 downto 0);
            q     : out std_logic_vector(width-1 downto 0)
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
    signal rtrd      : std_logic_vector(4 downto 0);
    signal aluormem  : std_logic_vector(31 downto 0);

    signal pcreg     : std_logic_vector(31 downto 0);
    signal pcplus4   : std_logic_vector(31 downto 0);
    signal signimmsh : std_logic_vector(31 downto 0);
    signal pcbranch  : std_logic_vector(31 downto 0);
    signal pcsrc     : std_logic;
    signal pcjump    : std_logic_vector(31 downto 0);
    signal pcnextbr  : std_logic_vector(31 downto 0);
    signal pcnext    : std_logic_vector(31 downto 0);
    signal lt        : std_logic;
    signal takebr    : std_logic;
    signal jtarget   : std_logic_vector(31 downto 0);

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

    wrmux: mux2
        generic map (
            width => 5
        )
        port map (
            d0 => instr(20 downto 16),
            d1 => instr(15 downto 11),
            s  => regdst,
            y  => rtrd
        );

    writereg <= "11111" when link = '1' and regdst = '0' else rtrd;

    se: signext
        port map (
            a => instr(15 downto 0),
            y => signimm
        );

    srcbmux: mux2
        port map (
            d0 => rfdata2,
            d1 => signimm,
            s  => alusrc,
            y  => srcb
        );

    resmux: mux2
        port map (
            d0 => aluresult,
            d1 => readdata,
            s  => memtoreg,
            y  => aluormem
        );

    result <= pcplus4 when link = '1' else aluormem;

    pcreg_ff: pc_comp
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

    lt <= '1' when signed(srca) < signed(rfdata2) else '0';

    with btype select
        takebr <= zeroflag             when "000",
                  lt                   when "001",
                  lt or zeroflag       when "010",
                  not (lt or zeroflag) when "011",
                  not lt               when "100",
                  '0'                  when others;

    pcsrc <= branch and takebr;

    pcbrmux: mux2
        port map (
            d0 => pcplus4,
            d1 => pcbranch,
            s  => pcsrc,
            y  => pcnextbr
        );

    pcjump <= pcplus4(31 downto 28) & instr(25 downto 0) & "00";

    with jtype select
        jtarget <= pcjump   when "00",
                   readdata when "01",
                   srca     when others;

    pcmux: mux2
        port map (
            d0 => pcnextbr,
            d1 => jtarget,
            s  => jump,
            y  => pcnext
        );

end rtl;
