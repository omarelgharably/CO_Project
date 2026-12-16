library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_bonus is
end tb_bonus;

architecture sim of tb_bonus is

    component mips is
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
    end component;

    component dmem is
        port (
            clk : in  std_logic;
            we  : in  std_logic;
            a   : in  std_logic_vector(31 downto 0);
            wd  : in  std_logic_vector(31 downto 0);
            rd  : out std_logic_vector(31 downto 0)
        );
    end component;

    type rom_type is array (0 to 127) of std_logic_vector(31 downto 0);
    constant rom : rom_type := (
        0   => x"2001fffe",
        1   => x"20020003",
        2   => x"20030003",
        3   => x"20090063",
        4   => x"200a0001",
        5   => x"40220001",
        6   => x"200a0000",
        7   => x"ac0a0000",
        8   => x"200a0001",
        9   => x"40410001",
        10  => x"200a0000",
        11  => x"ac0a0004",
        12  => x"200a0001",
        13  => x"40430001",
        14  => x"200a0000",
        15  => x"ac0a0008",
        16  => x"200a0001",
        17  => x"44220001",
        18  => x"200a0000",
        19  => x"ac0a000c",
        20  => x"200a0001",
        21  => x"44430001",
        22  => x"200a0000",
        23  => x"ac0a0010",
        24  => x"200a0001",
        25  => x"44410001",
        26  => x"200a0000",
        27  => x"ac0a0014",
        28  => x"200a0001",
        29  => x"48410001",
        30  => x"200a0000",
        31  => x"ac0a0018",
        32  => x"200a0001",
        33  => x"48430001",
        34  => x"200a0000",
        35  => x"ac0a001c",
        36  => x"200a0001",
        37  => x"48220001",
        38  => x"200a0000",
        39  => x"ac0a0020",
        40  => x"200a0001",
        41  => x"4c410001",
        42  => x"200a0000",
        43  => x"ac0a0024",
        44  => x"200a0001",
        45  => x"4c430001",
        46  => x"200a0000",
        47  => x"ac0a0028",
        48  => x"200a0001",
        49  => x"4c220001",
        50  => x"200a0000",
        51  => x"ac0a002c",
        52  => x"200a0001",
        53  => x"10430001",
        54  => x"200a0000",
        55  => x"ac0a0030",
        56  => x"200a0001",
        57  => x"10220001",
        58  => x"200a0000",
        59  => x"ac0a0034",
        60  => x"2004004d",
        61  => x"ac040064",
        62  => x"2005003c",
        63  => x"20060028",
        64  => x"5ca63800",
        65  => x"ac070038",
        66  => x"20080114",
        67  => x"59005800",
        68  => x"ac0900c8",
        69  => x"ac0b003c",
        70  => x"200c0124",
        71  => x"59800000",
        72  => x"ac0900c8",
        73  => x"ac000040",
        74  => x"200d013c",
        75  => x"ac0d0068",
        76  => x"200e0004",
        77  => x"51c00064",
        78  => x"ac0900c8",
        79  => x"200f0005",
        80  => x"ac0f0044",
        81  => x"20100154",
        82  => x"ac10006c",
        83  => x"5400006c",
        84  => x"ac0900c8",
        85  => x"ac1f0048",
        86  => x"20110007",
        87  => x"ac110054",
        88  => x"08000058",
        others => x"00000000"
    );

    type write_type is record
        adr : integer;
        dat : integer;
    end record;
    type write_list is array (natural range <>) of write_type;
    constant expected : write_list := (
        (0, 1),
        (4, 0),
        (8, 0),
        (12, 1),
        (16, 1),
        (20, 0),
        (24, 1),
        (28, 0),
        (32, 0),
        (36, 1),
        (40, 1),
        (44, 0),
        (48, 1),
        (52, 0),
        (100, 77),
        (56, 77),
        (60, 272),
        (64, 0),
        (104, 316),
        (68, 5),
        (108, 340),
        (72, 336),
        (84, 7)
    );

    function testname(i : integer) return string is
    begin
        case i is
            when 0 => return "blt: -2 < 3 is taken";
            when 1 => return "blt: 3 < -2 is not taken";
            when 2 => return "blt: 3 < 3 is not taken";
            when 3 => return "ble: -2 <= 3 is taken";
            when 4 => return "ble: 3 <= 3 is taken";
            when 5 => return "ble: 3 <= -2 is not taken";
            when 6 => return "bgt: 3 > -2 is taken";
            when 7 => return "bgt: 3 > 3 is not taken";
            when 8 => return "bgt: -2 > 3 is not taken";
            when 9 => return "bge: 3 >= -2 is taken";
            when 10 => return "bge: 3 >= 3 is taken";
            when 11 => return "bge: -2 >= 3 is not taken";
            when 12 => return "beq: 3 = 3 is still taken";
            when 13 => return "beq: -2 = 3 is still not taken";
            when 14 => return "setup: store 77 at address 100";
            when 15 => return "lwr: $7 = mem[$5 + $6] = mem[100] = 77";
            when 16 => return "jalr: jumps to $8 and saves PC+4 in $11";
            when 17 => return "jalr with rd = $0: jumps, $0 stays 0";
            when 18 => return "setup: store jm target address at 104";
            when 19 => return "jm: jumps to the address stored at mem[$14 + 100]";
            when 20 => return "setup: store jalm target address at 108";
            when 21 => return "jalm: jumps to mem[108] and saves PC+4 in $31";
            when 22 => return "end: 7 written to address 84";
            when others => return "extra write";
        end case;
    end function;

    signal clk       : std_logic := '0';
    signal reset     : std_logic := '1';
    signal memwrite  : std_logic;
    signal pc        : std_logic_vector(31 downto 0);
    signal instr     : std_logic_vector(31 downto 0);
    signal readdata  : std_logic_vector(31 downto 0);
    signal aluout    : std_logic_vector(31 downto 0);
    signal writedata : std_logic_vector(31 downto 0);
    signal done      : boolean := false;

begin

    cpu: mips
        port map (
            clk       => clk,
            reset     => reset,
            instr     => instr,
            readdata  => readdata,
            memwrite  => memwrite,
            pc        => pc,
            aluout    => aluout,
            writedata => writedata
        );

    dm: dmem
        port map (
            clk => clk,
            we  => memwrite,
            a   => aluout,
            wd  => writedata,
            rd  => readdata
        );

    instr <= rom(to_integer(unsigned(pc(8 downto 2))));

    clkgen: process
    begin
        while not done loop
            clk <= '0';
            wait for 5 ns;
            clk <= '1';
            wait for 5 ns;
        end loop;
        wait;
    end process;

    reset <= '1', '0' after 22 ns;

    check: process
        variable n     : integer := 0;
        variable fails : integer := 0;
    begin
        wait until reset = '0';
        for cycle in 1 to 400 loop
            wait until falling_edge(clk);
            if memwrite = '1' then
                if n <= expected'high and to_integer(unsigned(aluout)) = expected(n).adr
                   and to_integer(signed(writedata)) = expected(n).dat then
                    report "PASS: " & testname(n);
                else
                    report "FAIL: " & testname(n) & " (address " & integer'image(to_integer(unsigned(aluout)))
                         & ", data " & integer'image(to_integer(signed(writedata))) & ")";
                    fails := fails + 1;
                end if;
                n := n + 1;
                exit when n > expected'high;
            end if;
        end loop;
        if n <= expected'high then
            report "FAIL: only " & integer'image(n) & " of " & integer'image(expected'length) & " writes happened";
            fails := fails + 1;
        end if;
        if fails = 0 then
            report "BONUS: ALL TESTS PASSED";
        else
            report "BONUS: " & integer'image(fails) & " TEST(S) FAILED";
        end if;
        done <= true;
        wait;
    end process;

end sim;
