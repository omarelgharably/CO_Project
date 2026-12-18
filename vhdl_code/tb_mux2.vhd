library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_mux2 is
end tb_mux2;

architecture sim of tb_mux2 is
    signal I0_32, I1_32, y_32 : std_logic_vector(31 downto 0);
    signal I0_5, I1_5, y_5    : std_logic_vector(4 downto 0);
    signal S                  : std_logic := '0';
begin

    uut32 : entity work.Mux2
        generic map (
            n => 32
        )
        port map (
            I0 => I0_32,
            I1 => I1_32,
            S  => S,
            y  => y_32
        );

    uut5 : entity work.Mux2
        generic map (
            n => 5
        )
        port map (
            I0 => I0_5,
            I1 => I1_5,
            S  => S,
            y  => y_5
        );

    stim : process
        variable errors : integer := 0;

        procedure check32(name : string; expected : std_logic_vector(31 downto 0)) is
        begin
            if y_32 /= expected then
                report "FAIL: " & name severity error;
                errors := errors + 1;
            else
                report "PASS: " & name;
            end if;
        end procedure;

        procedure check5(name : string; expected : std_logic_vector(4 downto 0)) is
        begin
            if y_5 /= expected then
                report "FAIL: " & name severity error;
                errors := errors + 1;
            else
                report "PASS: " & name;
            end if;
        end procedure;

    begin
        I0_32 <= x"AAAAAAAA";
        I1_32 <= x"55555555";
        I0_5  <= "00111";
        I1_5  <= "01011";

        S <= '0';
        wait for 10 ns;
        check32("32-bit, S=0 selects I0", x"AAAAAAAA");
        check5("5-bit, S=0 selects I0 (rt = 7)", "00111");

        S <= '1';
        wait for 10 ns;
        check32("32-bit, S=1 selects I1", x"55555555");
        check5("5-bit, S=1 selects I1 (rd = 11)", "01011");

        I1_32 <= x"00000054";
        wait for 10 ns;
        check32("32-bit, output follows I1 when it changes", x"00000054");

        S <= '0';
        I0_32 <= x"00000007";
        wait for 10 ns;
        check32("32-bit, back to I0 after switching", x"00000007");

        if errors = 0 then
            report "MUX2: ALL TESTS PASSED";
        else
            report "MUX2: " & integer'image(errors) & " TEST(S) FAILED" severity error;
        end if;
        wait;
    end process;

end sim;
