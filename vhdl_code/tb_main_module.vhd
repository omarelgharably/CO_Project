library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_main_module is
end tb_main_module;

architecture sim of tb_main_module is
    signal clk       : std_logic := '0';
    signal rst       : std_logic := '1';
    signal writedata : std_logic_vector(31 downto 0);
    signal dataadr   : std_logic_vector(31 downto 0);
    signal memwrite  : std_logic;
    signal done      : boolean := false;
begin

    uut : entity work.main_module
        port map (
            CLK       => clk,
            RST       => rst,
            writedata => writedata,
            dataadr   => dataadr,
            memwrite  => memwrite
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

    reset_gen : process
    begin
        rst <= '1';
        wait for 22 ns;
        rst <= '0';
        wait;
    end process;

    monitor : process
        variable errors   : integer := 0;
        variable cycles   : integer := 0;
        variable finished : boolean := false;
    begin
        wait until rst = '0';

        while not finished loop
            wait until falling_edge(clk);
            cycles := cycles + 1;

            if memwrite = '1' then
                if dataadr = x"00000054" and writedata = x"00000007" then
                    report "PASS: sw $2, 84($0) wrote 7 to address 84";
                    finished := true;
                elsif dataadr = x"00000050" and writedata = x"00000007" then
                    report "PASS: sw $7, 68($3) wrote 7 to address 80";
                else
                    report "FAIL: unexpected write, address "
                           & integer'image(to_integer(unsigned(dataadr)))
                           & ", data "
                           & integer'image(to_integer(signed(writedata)))
                           severity error;
                    errors := errors + 1;
                    finished := true;
                end if;
            end if;

            if cycles >= 40 and not finished then
                report "FAIL: no write of 7 to address 84 within 40 cycles" severity error;
                errors := errors + 1;
                finished := true;
            end if;
        end loop;

        done <= true;

        if errors = 0 then
            report "MAIN_MODULE: TEST PROGRAM PASSED (7 written to address 84)";
        else
            report "MAIN_MODULE: TEST PROGRAM FAILED" severity error;
        end if;
        wait;
    end process;

end sim;
