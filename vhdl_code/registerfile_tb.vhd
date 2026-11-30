library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity registerfile_tb is
end registerfile_tb;

architecture sim of registerfile_tb is

    component registerfile
        port (
            clk        : in  std_logic;
            write_ena  : in  std_logic;
            read_sel1  : in  std_logic_vector(4 downto 0);
            read_sel2  : in  std_logic_vector(4 downto 0);
            write_sel  : in  std_logic_vector(4 downto 0);
            write_data : in  std_logic_vector(31 downto 0);
            data1      : out std_logic_vector(31 downto 0);
            data2      : out std_logic_vector(31 downto 0)
        );
    end component;

    signal clk        : std_logic := '0';
    signal write_ena  : std_logic := '0';
    signal read_sel1  : std_logic_vector(4 downto 0)  := (others => '0');
    signal read_sel2  : std_logic_vector(4 downto 0)  := (others => '0');
    signal write_sel  : std_logic_vector(4 downto 0)  := (others => '0');
    signal write_data : std_logic_vector(31 downto 0) := (others => '0');
    signal data1      : std_logic_vector(31 downto 0);
    signal data2      : std_logic_vector(31 downto 0);

    signal done : boolean := false;
    constant T  : time := 10 ns;


begin

    uut : registerfile
        port map (
            clk        => clk,
            write_ena  => write_ena,
            read_sel1  => read_sel1,
            read_sel2  => read_sel2,
            write_sel  => write_sel,
            write_data => write_data,
            data1      => data1,
            data2      => data2
        );

    
    clk_proc : process
    begin
        while not done loop
            clk <= '0'; wait for T/2;
            clk <= '1'; wait for T/2;
        end loop;
        wait;
    end process;

    stim : process
        constant ZERO : std_logic_vector(31 downto 0) := (others => '0');
        constant ONES : std_logic_vector(31 downto 0) := (others => '1');

        
        procedure do_write(sel : in integer; val : in std_logic_vector(31 downto 0)) is
        begin
            write_sel  <= std_logic_vector(to_unsigned(sel, 5));
            write_data <= val;
            write_ena  <= '1';
            wait until rising_edge(clk);
            wait for 1 ns;
            write_ena  <= '0';
        end procedure;

        
        procedure do_read(a : in integer; b : in integer) is
        begin
            read_sel1 <= std_logic_vector(to_unsigned(a, 5));
            read_sel2 <= std_logic_vector(to_unsigned(b, 5));
            wait for 1 ns;
        end procedure;
    begin
        wait for 2 ns;

       
        do_read(17, 31);
        assert data1 = ZERO and data2 = ZERO
            report "TEST 1 FAILED: registers do not start at 0" severity error;
        report "TEST 1 done: reset values";

        
        write_sel  <= "10001";                
        write_data <= x"DEADBEEF";
        write_ena  <= '0';
        wait until rising_edge(clk);
        wait for 1 ns;
        do_read(17, 17);
        assert data1 = ZERO
            report "TEST 2 FAILED: wrote with write_ena = 0" severity error;
        report "TEST 2 done: write disabled";


        do_write(8, x"0000000A");
        do_read(8, 0);
        assert data1 = x"0000000A"
            report "TEST 3 FAILED: $8 not written" severity error;
        assert data2 = ZERO
            report "TEST 3 FAILED: $0 not zero" severity error;
        report "TEST 3 done: write/read $8";


        do_write(9, x"FFFFFFF7");              
        do_read(8, 9);
        assert data1 = x"0000000A" and data2 = x"FFFFFFF7"
            report "TEST 4 FAILED: simultaneous read" severity error;
        report "TEST 4 done: simultaneous reads";

    
        do_write(0, ONES);
        do_read(0, 0);
        assert data1 = ZERO and data2 = ZERO
            report "TEST 5 FAILED: $0 was modified" severity error;
        report "TEST 5 done: $0 stays 0";


        do_write(31, x"12345678");
        do_read(31, 8);
        assert data1 = x"12345678" and data2 = x"0000000A"
            report "TEST 6 FAILED: $31" severity error;
        report "TEST 6 done: $31";


        read_sel1 <= "01000";                  
        wait for 1 ns;
        assert data1 = x"0000000A"
            report "TEST 7 FAILED: read of $8" severity error;
        read_sel1 <= "01001";                  
        wait for 1 ns;
        assert data1 = x"FFFFFFF7"
            report "TEST 7 FAILED: read not combinational" severity error;
        report "TEST 7 done: combinational read";


        do_write(8, x"00000007");
        do_read(8, 9);
        assert data1 = x"00000007" and data2 = x"FFFFFFF7"
            report "TEST 8 FAILED: overwrite $8" severity error;
        report "TEST 8 done: overwrite";

        
        for i in 1 to 31 loop
            do_write(i, std_logic_vector(to_unsigned(i * 100, 32)));
        end loop;
        for i in 1 to 31 loop
            do_read(i, 0);
            assert data1 = std_logic_vector(to_unsigned(i * 100, 32))
                report "TEST 9 FAILED: register " & integer'image(i) severity error;
            assert data2 = ZERO
                report "TEST 9 FAILED: $0 changed" severity error;
        end loop;
        report "TEST 9 done: all registers";

        
        wait for 2 * T;
        done <= true;
        wait;
    end process;

end sim;