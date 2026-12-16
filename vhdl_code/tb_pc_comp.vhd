library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_pc_comp is
end tb_pc_comp;

architecture sim of tb_pc_comp is
    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';
    signal d     : std_logic_vector(31 downto 0) := (others => '0');
    signal q     : std_logic_vector(31 downto 0);
    signal d5    : std_logic_vector(4 downto 0) := (others => '0');
    signal q5    : std_logic_vector(4 downto 0);
    signal done  : boolean := false;
begin

    uut : entity work.pc_comp
        port map (
            clk   => clk,
            reset => reset,
            d     => d,
            q     => q
        );

    uut5 : entity work.pc_comp
        generic map (
            width => 5
        )
        port map (
            clk   => clk,
            reset => reset,
            d     => d5,
            q     => q5
        );

    clock_gen : process
    begin
        while not done loop
            clk <= '0';
            wait for 5 ns;
            clk <= '1';
            wait for 5 ns;
        end loop;
        wait;
    end process;

    stim : process
        variable errors : integer := 0;

        procedure check(name : string; expected : std_logic_vector(31 downto 0)) is
        begin
            if q /= expected then
                report "FAIL: " & name severity error;
                errors := errors + 1;
            else
                report "PASS: " & name;
            end if;
        end procedure;

    begin
        d <= x"12345678";
        wait for 12 ns;
        check("reset holds q at 0 even with clock edges", x"00000000");

        wait until falling_edge(clk);
        reset <= '0';
        d     <= x"00000004";
        wait for 2 ns;
        check("no change before the rising edge", x"00000000");

        wait until rising_edge(clk);
        wait for 1 ns;
        check("loads d on the rising edge (PC = 4)", x"00000004");

        wait until falling_edge(clk);
        d <= x"00000028";
        wait for 2 ns;
        check("holds value between edges", x"00000004");

        wait until rising_edge(clk);
        wait for 1 ns;
        check("loads next value (branch target 0x28)", x"00000028");

        wait for 2 ns;
        reset <= '1';
        wait for 1 ns;
        check("reset clears q immediately (asynchronous)", x"00000000");

        reset <= '0';
        d5    <= "10101";
        wait until rising_edge(clk);
        wait for 1 ns;
        if q5 /= "10101" then
            report "FAIL: 5-bit instance loads d" severity error;
            errors := errors + 1;
        else
            report "PASS: 5-bit instance loads d";
        end if;

        if errors = 0 then
            report "PC_COMP: ALL TESTS PASSED";
        else
            report "PC_COMP: " & integer'image(errors) & " TEST(S) FAILED" severity error;
        end if;
        done <= true;
        wait;
    end process;

end sim;
