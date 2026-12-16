library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_imem is
end tb_imem;

architecture sim of tb_imem is
    signal a  : std_logic_vector(5 downto 0) := (others => '0');
    signal rd : std_logic_vector(31 downto 0);

    type program_type is array (0 to 17) of std_logic_vector(31 downto 0);
    constant program : program_type := (
        x"20020005", x"2003000c", x"2067fff7", x"00e22025", x"00642824", x"00a42820",
        x"10a7000a", x"0064202a", x"10800001", x"20050000", x"00e2202a", x"00853820",
        x"00e23822", x"ac670044", x"8c020050", x"08000011", x"20020001", x"ac020054"
    );
begin

    uut : entity work.imem
        port map (
            a  => a,
            rd => rd
        );

    stim : process
        variable errors : integer := 0;
    begin
        for i in 0 to 17 loop
            a <= std_logic_vector(to_unsigned(i, 6));
            wait for 10 ns;
            if rd /= program(i) then
                report "FAIL: instruction at address " & integer'image(i * 4) severity error;
                errors := errors + 1;
            else
                report "PASS: instruction at address " & integer'image(i * 4);
            end if;
        end loop;

        a <= std_logic_vector(to_unsigned(18, 6));
        wait for 10 ns;
        if rd /= x"00000000" then
            report "FAIL: empty word after the program is 0" severity error;
            errors := errors + 1;
        else
            report "PASS: empty word after the program is 0";
        end if;

        a <= std_logic_vector(to_unsigned(63, 6));
        wait for 10 ns;
        if rd /= x"00000000" then
            report "FAIL: last word (63) is 0" severity error;
            errors := errors + 1;
        else
            report "PASS: last word (63) is 0";
        end if;

        if errors = 0 then
            report "IMEM: ALL TESTS PASSED";
        else
            report "IMEM: " & integer'image(errors) & " TEST(S) FAILED" severity error;
        end if;
        wait;
    end process;

end sim;
