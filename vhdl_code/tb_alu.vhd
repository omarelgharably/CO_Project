-- ============================================================
-- tb_alu.vhd  -  testbench for the alu
-- Each test applies data1, data2 and aluop, waits 10 ns, and
-- checks dataout and zflag against the expected values.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity tb_alu is
end tb_alu;

architecture sim of tb_alu is
    signal data1, data2 : std_logic_vector(31 downto 0) := (others => '0');
    signal aluop        : std_logic_vector(3 downto 0)  := "0000";
    signal dataout      : std_logic_vector(31 downto 0);
    signal zflag        : std_logic;
begin

    uut : entity work.alu
        port map (
            data1   => data1,
            data2   => data2,
            aluop   => aluop,
            dataout => dataout,
            zflag   => zflag
        );

    stim : process
        variable errors : integer := 0;

        procedure test(name       : string;
                       a, b       : std_logic_vector(31 downto 0);
                       op         : std_logic_vector(3 downto 0);
                       expected   : std_logic_vector(31 downto 0);
                       expected_z : std_logic) is
        begin
            data1 <= a;
            data2 <= b;
            aluop <= op;
            wait for 10 ns;
            if dataout /= expected or zflag /= expected_z then
                report "FAIL: " & name severity error;
                errors := errors + 1;
            else
                report "PASS: " & name;
            end if;
        end procedure;

    begin
        --    name                      data1        data2        aluop   expected     zflag
        test("AND",                   x"0000FF0F", x"00000FF0", "0000", x"00000F00", '0');
        test("AND -> zero",           x"F0F0F0F0", x"0F0F0F0F", "0000", x"00000000", '1');
        test("OR",                    x"0000FF00", x"000000FF", "0001", x"0000FFFF", '0');
        test("ADD 7 + 5",             x"00000007", x"00000005", "0010", x"0000000C", '0');
        test("ADD -1 + 3",            x"FFFFFFFF", x"00000003", "0010", x"00000002", '0');
        test("ADD overflow wraps",    x"FFFFFFFF", x"00000001", "0010", x"00000000", '1');
        test("SUB 10 - 3",            x"0000000A", x"00000003", "0110", x"00000007", '0');
        test("SUB 3 - 10 = -7",       x"00000003", x"0000000A", "0110", x"FFFFFFF9", '0');
        test("SUB equal -> zero",     x"12345678", x"12345678", "0110", x"00000000", '1');
        test("NOR",                   x"0000FFFF", x"00FF0000", "1100", x"FF000000", '0');
        test("NOR 0,0 -> all ones",   x"00000000", x"00000000", "1100", x"FFFFFFFF", '0');
        test("SLT 3 < 5",             x"00000003", x"00000005", "0111", x"00000001", '0');
        test("SLT 5 < 3",             x"00000005", x"00000003", "0111", x"00000000", '1');
        test("SLT -1 < 1 (signed)",   x"FFFFFFFF", x"00000001", "0111", x"00000001", '0');
        test("SLT 1 < -1 (signed)",   x"00000001", x"FFFFFFFF", "0111", x"00000000", '1');
        test("SLT equal",             x"00000004", x"00000004", "0111", x"00000000", '1');
        test("SLT overflow case",     x"80000000", x"00000001", "0111", x"00000001", '0');
        test("unknown aluop -> 0",    x"00000004", x"00000004", "1111", x"00000000", '1');

        if errors = 0 then
            report "ALU: ALL TESTS PASSED";
        else
            report "ALU: " & integer'image(errors) & " TEST(S) FAILED" severity error;
        end if;
        wait;
    end process;

end sim;
