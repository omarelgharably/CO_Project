library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_mux2 is
end tb_mux2;

architecture sim of tb_mux2 is
    signal d0_32, d1_32, y_32 : std_logic_vector(31 downto 0);
    signal d0_5, d1_5, y_5    : std_logic_vector(4 downto 0);
    signal s                  : std_logic := '0';
begin

    uut32 : entity work.mux2
        port map (
            d0 => d0_32,
            d1 => d1_32,
            s  => s,
            y  => y_32
        );

    uut5 : entity work.mux2
        generic map (
            width => 5
        )
        port map (
            d0 => d0_5,
            d1 => d1_5,
            s  => s,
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
        d0_32 <= x"AAAAAAAA";
        d1_32 <= x"55555555";
        d0_5  <= "00111";
        d1_5  <= "01011";

        s <= '0';
        wait for 10 ns;
        check32("32-bit, s=0 selects d0", x"AAAAAAAA");
        check5("5-bit, s=0 selects d0 (rt = 7)", "00111");

        s <= '1';
        wait for 10 ns;
        check32("32-bit, s=1 selects d1", x"55555555");
        check5("5-bit, s=1 selects d1 (rd = 11)", "01011");

        d1_32 <= x"00000054";
        wait for 10 ns;
        check32("32-bit, output follows d1 when it changes", x"00000054");

        s <= '0';
        d0_32 <= x"00000007";
        wait for 10 ns;
        check32("32-bit, back to d0 after switching", x"00000007");

        if errors = 0 then
            report "MUX2: ALL TESTS PASSED";
        else
            report "MUX2: " & integer'image(errors) & " TEST(S) FAILED" severity error;
        end if;
        wait;
    end process;

end sim;
