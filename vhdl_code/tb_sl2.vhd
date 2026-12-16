library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_sl2 is
end tb_sl2;

architecture sim of tb_sl2 is
    signal a : std_logic_vector(31 downto 0) := (others => '0');
    signal y : std_logic_vector(31 downto 0);
begin

    uut : entity work.sl2
        port map (
            a => a,
            y => y
        );

    stim : process
        variable errors : integer := 0;

        procedure test(name     : string;
                       input    : std_logic_vector(31 downto 0);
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
        test("0 stays 0",                       x"00000000", x"00000000");
        test("1 -> 4 (beq around offset)",      x"00000001", x"00000004");
        test("10 -> 40 (beq end offset)",       x"0000000A", x"00000028");
        test("0x11 -> 0x44 (j end target)",     x"00000011", x"00000044");
        test("-2 -> -8 (negative offset)",      x"FFFFFFFE", x"FFFFFFF8");
        test("top 2 bits are dropped",          x"C0000001", x"00000004");
        test("all ones -> ...FFFC",             x"FFFFFFFF", x"FFFFFFFC");

        if errors = 0 then
            report "SL2: ALL TESTS PASSED";
        else
            report "SL2: " & integer'image(errors) & " TEST(S) FAILED" severity error;
        end if;
        wait;
    end process;

end sim;
