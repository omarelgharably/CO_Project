library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_adder is
end tb_adder;

architecture sim of tb_adder is
    signal a : std_logic_vector(31 downto 0) := (others => '0');
    signal b : std_logic_vector(31 downto 0) := (others => '0');
    signal y : std_logic_vector(31 downto 0);
begin

    uut : entity work.adder
        port map (
            a => a,
            b => b,
            y => y
        );

    stim : process
        variable errors : integer := 0;

        procedure test(name     : string;
                       x1, x2   : std_logic_vector(31 downto 0);
                       expected : std_logic_vector(31 downto 0)) is
        begin
            a <= x1;
            b <= x2;
            wait for 10 ns;
            if y /= expected then
                report "FAIL: " & name severity error;
                errors := errors + 1;
            else
                report "PASS: " & name;
            end if;
        end procedure;

    begin
        test("0 + 0",                               x"00000000", x"00000000", x"00000000");
        test("PC + 4 from reset (0 + 4)",           x"00000000", x"00000004", x"00000004");
        test("PC + 4 (0x20 + 4)",                   x"00000020", x"00000004", x"00000024");
        test("beq target (0x24 + 4)",               x"00000024", x"00000004", x"00000028");
        test("beq target (0x1C + 40)",              x"0000001C", x"00000028", x"00000044");
        test("negative offset (0x30 + -8)",         x"00000030", x"FFFFFFF8", x"00000028");
        test("wraps around (0xFFFFFFFC + 4)",       x"FFFFFFFC", x"00000004", x"00000000");
        test("large values",                        x"7FFFFFFF", x"00000001", x"80000000");

        if errors = 0 then
            report "ADDER: ALL TESTS PASSED";
        else
            report "ADDER: " & integer'image(errors) & " TEST(S) FAILED" severity error;
        end if;
        wait;
    end process;

end sim;
