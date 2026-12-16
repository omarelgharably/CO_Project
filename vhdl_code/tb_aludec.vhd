library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_aludec is
end tb_aludec;

architecture sim of tb_aludec is
    signal funct      : std_logic_vector(5 downto 0) := (others => '0');
    signal aluop      : std_logic_vector(1 downto 0) := "00";
    signal alucontrol : std_logic_vector(3 downto 0);
begin

    uut : entity work.aludec
        port map (
            funct      => funct,
            aluop      => aluop,
            alucontrol => alucontrol
        );

    stim : process
        variable errors : integer := 0;

        procedure test(name     : string;
                       op       : std_logic_vector(1 downto 0);
                       fn       : std_logic_vector(5 downto 0);
                       expected : std_logic_vector(3 downto 0)) is
        begin
            aluop <= op;
            funct <= fn;
            wait for 10 ns;
            if alucontrol /= expected then
                report "FAIL: " & name severity error;
                errors := errors + 1;
            else
                report "PASS: " & name;
            end if;
        end procedure;

    begin
        test("aluop 00 -> ADD (lw/sw/addi)",       "00", "000000", "0010");
        test("aluop 00 ignores funct",             "00", "100010", "0010");
        test("aluop 01 -> SUB (beq)",              "01", "000000", "0110");
        test("aluop 01 ignores funct",             "01", "100100", "0110");
        test("R-type add  (100000) -> 0010",       "10", "100000", "0010");
        test("R-type sub  (100010) -> 0110",       "10", "100010", "0110");
        test("R-type and  (100100) -> 0000",       "10", "100100", "0000");
        test("R-type or   (100101) -> 0001",       "10", "100101", "0001");
        test("R-type nor  (100111) -> 1100",       "10", "100111", "1100");
        test("R-type slt  (101010) -> 0111",       "10", "101010", "0111");
        test("R-type unknown funct -> 1111",       "10", "000000", "1111");
        test("aluop 11 (unused) -> 1111",          "11", "100000", "1111");

        if errors = 0 then
            report "ALUDEC: ALL TESTS PASSED";
        else
            report "ALUDEC: " & integer'image(errors) & " TEST(S) FAILED" severity error;
        end if;
        wait;
    end process;

end sim;
