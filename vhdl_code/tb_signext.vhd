library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_signext is
end tb_signext;

architecture sim of tb_signext is
    signal a : std_logic_vector(15 downto 0) := (others => '0');
    signal y : std_logic_vector(31 downto 0);
begin

    uut : entity work.signext
        port map (
            a => a,
            y => y
        );

    stim : process
        variable errors : integer := 0;

        procedure test(name     : string;
                       input    : std_logic_vector(15 downto 0);
                       expected : std_logic_vector(31 downto 0)) is
        begin
            a <= input;
            wait for 10 ns;
            if y /= expected then
                report "FAIL: " & name severity error;
                errors := errors + 1;
            else
                report "PASS: " & name;
            end if;
        end procedure;

    begin
        test("zero",                       x"0000", x"00000000");
        test("+5 (addi $2,$0,5)",          x"0005", x"00000005");
        test("+80 (lw offset)",            x"0050", x"00000050");
        test("-9 (addi $7,$3,-9)",         x"FFF7", x"FFFFFFF7");
        test("-1",                         x"FFFF", x"FFFFFFFF");
        test("largest positive 0x7FFF",    x"7FFF", x"00007FFF");
        test("most negative 0x8000",       x"8000", x"FFFF8000");

        if errors = 0 then
            report "SIGNEXT: ALL TESTS PASSED";
        else
            report "SIGNEXT: " & integer'image(errors) & " TEST(S) FAILED" severity error;
        end if;
        wait;
    end process;

end sim;
