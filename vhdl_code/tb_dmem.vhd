library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_dmem is
end tb_dmem;

architecture sim of tb_dmem is
    signal clk  : std_logic := '0';
    signal we   : std_logic := '0';
    signal re   : std_logic := '1';
    signal a    : std_logic_vector(31 downto 0) := (others => '0');
    signal wd   : std_logic_vector(31 downto 0) := (others => '0');
    signal rd   : std_logic_vector(31 downto 0);
    signal done : boolean := false;
begin

    uut : entity work.dmem
        port map (
            clk => clk,
            we  => we,
            re  => re,
            a   => a,
            wd  => wd,
            rd  => rd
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
            if rd /= expected then
                report "FAIL: " & name severity error;
                errors := errors + 1;
            else
                report "PASS: " & name;
            end if;
        end procedure;

        procedure write_word(addr, data : std_logic_vector(31 downto 0)) is
        begin
            wait until falling_edge(clk);
            a  <= addr;
            wd <= data;
            we <= '1';
            wait until falling_edge(clk);
            we <= '0';
        end procedure;

        procedure read_word(addr : std_logic_vector(31 downto 0)) is
        begin
            a <= addr;
            wait for 1 ns;
        end procedure;

    begin
        read_word(x"00000050");
        check("memory starts at zero (address 80)", x"00000000");

        wait until falling_edge(clk);
        a  <= x"00000050";
        wd <= x"00000007";
        we <= '1';
        wait for 2 ns;
        check("no write before the clock edge", x"00000000");
        wait until rising_edge(clk);
        wait for 1 ns;
        check("write happens on the rising edge (sw 7 -> 80)", x"00000007");
        wait until falling_edge(clk);
        we <= '0';

        write_word(x"00000054", x"00000007");
        read_word(x"00000054");
        check("write 7 to address 84, read it back", x"00000007");

        read_word(x"00000050");
        check("address 80 still holds 7", x"00000007");

        wait until falling_edge(clk);
        a  <= x"00000050";
        wd <= x"DEADBEEF";
        we <= '0';
        wait until falling_edge(clk);
        read_word(x"00000050");
        check("we=0 does not write", x"00000007");

        write_word(x"00000000", x"12345678");
        write_word(x"000000FC", x"CAFEF00D");
        read_word(x"00000000");
        check("first word (address 0)", x"12345678");
        read_word(x"000000FC");
        check("last word (address 252)", x"CAFEF00D");

        read_word(x"00000051");
        check("byte offset bits 1..0 ignored (81 reads word 80)", x"00000007");

        read_word(x"00000150");
        check("only bits 7..2 used (address 336 wraps to 80)", x"00000007");

        re <= '0';
        read_word(x"00000050");
        check("re=0 gives no read data (memread off)", x"00000000");
        re <= '1';

        if errors = 0 then
            report "DMEM: ALL TESTS PASSED";
        else
            report "DMEM: " & integer'image(errors) & " TEST(S) FAILED" severity error;
        end if;
        done <= true;
        wait;
    end process;

end sim;
