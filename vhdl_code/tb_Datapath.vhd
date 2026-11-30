library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_datapath is
end tb_datapath;

architecture sim of tb_datapath is

    constant OP_AND : std_logic_vector(3 downto 0) := "0000";
    constant OP_OR  : std_logic_vector(3 downto 0) := "0001";
    constant OP_ADD : std_logic_vector(3 downto 0) := "0010";
    constant OP_SUB : std_logic_vector(3 downto 0) := "0110";
    constant OP_NOR : std_logic_vector(3 downto 0) := "1100";
    constant OP_SLT : std_logic_vector(3 downto 0) := "0111";

    signal clk          : std_logic := '0';
    signal reset        : std_logic := '0';
    signal instr        : std_logic_vector(31 downto 0) := (others => '0');
    signal aluoperation : std_logic_vector(3 downto 0)  := (others => '0');
    signal regwrite     : std_logic := '0';
    signal zero         : std_logic;
    signal aluout       : std_logic_vector(31 downto 0);
    signal done         : boolean := false;

    function make_r(rs, rt, rd : integer) return std_logic_vector is
        variable v : std_logic_vector(31 downto 0) := (others => '0');
    begin
        v(25 downto 21) := std_logic_vector(to_unsigned(rs, 5));
        v(20 downto 16) := std_logic_vector(to_unsigned(rt, 5));
        v(15 downto 11) := std_logic_vector(to_unsigned(rd, 5));
        return v;
    end function;

begin

    uut: entity work.datapath
        port map (
            clk          => clk,
            reset        => reset,
            instr        => instr,
            aluoperation => aluoperation,
            regwrite     => regwrite,
            zero         => zero,
            aluout       => aluout
        );

    clock_gen: process
    begin
        while not done loop
            clk <= '0';
            wait for 5 ns;
            clk <= '1';
            wait for 5 ns;
        end loop;
        wait;
    end process;

    stimulus: process

        procedure run (
            name    : string;
            rs      : integer;
            rt      : integer;
            rd      : integer;
            op      : std_logic_vector(3 downto 0);
            we      : std_logic;
            exp_res : integer;
            exp_z   : std_logic
        ) is
        begin
            instr        <= make_r(rs, rt, rd);
            aluoperation <= op;
            regwrite     <= we;
            wait for 2 ns;
            assert aluout = std_logic_vector(to_signed(exp_res, 32))
                report "FAIL (aluout): " & name severity error;
            assert zero = exp_z
                report "FAIL (zero): " & name severity error;
            wait until rising_edge(clk);
            wait for 1 ns;
        end procedure;

    begin

        run("preload $1 = nor $0,$0",   0, 0,  1, OP_NOR, '1', -1, '0');
        run("preload $2 = sub $0,$1",   0, 1,  2, OP_SUB, '1',  1, '0');
        run("preload $3 = add $2,$2",   2, 2,  3, OP_ADD, '1',  2, '0');
        run("preload $4 = add $3,$2",   3, 2,  4, OP_ADD, '1',  3, '0');
        run("preload $5 = add $4,$3",   4, 3,  5, OP_ADD, '1',  5, '0');
        run("preload $6 = add $5,$5",   5, 5,  6, OP_ADD, '1', 10, '0');
        run("preload $7 = add $6,$3",   6, 3,  7, OP_ADD, '1', 12, '0');

        run("add  12+10",               7, 6,  8, OP_ADD, '1',  22, '0');
        run("sub  12-10",               7, 6,  9, OP_SUB, '1',   2, '0');
        run("and  12&10",               7, 6, 10, OP_AND, '1',   8, '0');
        run("or   12|10",               7, 6, 11, OP_OR,  '1',  14, '0');
        run("nor  12,10",               7, 6, 12, OP_NOR, '1', -15, '0');
        run("slt  10<12 true",          6, 7, 13, OP_SLT, '1',   1, '0');
        run("slt  12<10 false",         7, 6, 14, OP_SLT, '1',   0, '1');
        run("sub  12-12 zero flag",     7, 7, 15, OP_SUB, '1',   0, '1');
        run("slt  -1<1 signed",         1, 2, 16, OP_SLT, '1',   1, '0');

        run("regwrite=0 attempt",       7, 6, 17, OP_ADD, '0',  22, '0');
        run("check $17 not written",   17, 0, 18, OP_ADD, '1',   0, '1');
        run("check $8 was written",     8, 0, 19, OP_ADD, '1',  22, '0');

        run("write to $0 attempt",      0, 0,  0, OP_NOR, '1',  -1, '0');
        run("check $0 still zero",      0, 0, 20, OP_ADD, '1',   0, '1');

        report "Testbench finished. If no FAIL messages appeared, all tests passed." severity note;
        done <= true;
        wait;
    end process;

end sim;