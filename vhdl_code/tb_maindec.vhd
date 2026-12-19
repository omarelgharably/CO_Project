library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_maindec is
end tb_maindec;

architecture sim of tb_maindec is
    signal op       : std_logic_vector(5 downto 0) := (others => '0');
    signal regwrite : std_logic;
    signal regdst   : std_logic;
    signal alusrc   : std_logic;
    signal branch   : std_logic;
    signal memread  : std_logic;
    signal memwrite : std_logic;
    signal memtoreg : std_logic;
    signal jump     : std_logic;
    signal aluop    : std_logic_vector(1 downto 0);
begin

    uut : entity work.maindec
        port map (
            op       => op,
            regwrite => regwrite,
            regdst   => regdst,
            alusrc   => alusrc,
            branch   => branch,
            memread  => memread,
            memwrite => memwrite,
            memtoreg => memtoreg,
            jump     => jump,
            aluop    => aluop
        );

    stim : process
        variable errors : integer := 0;

        procedure test(name     : string;
                       opcode   : std_logic_vector(5 downto 0);
                       expected : std_logic_vector(9 downto 0)) is
            variable got : std_logic_vector(9 downto 0);
        begin
            op <= opcode;
            wait for 10 ns;
            got := regwrite & regdst & alusrc & branch & memread & memwrite & memtoreg & jump & aluop;
            if got /= expected then
                report "FAIL: " & name severity error;
                errors := errors + 1;
            else
                report "PASS: " & name;
            end if;
        end procedure;

    begin
        test("R-type (000000)",          "000000", "1100000010");
        test("lw     (100011)",          "100011", "1010101000");
        test("sw     (101011)",          "101011", "0010010000");
        test("beq    (000100)",          "000100", "0001000001");
        test("addi   (001000)",          "001000", "1010000000");
        test("j      (000010)",          "000010", "0000000100");
        test("unknown opcode -> all 0",  "111111", "0000000000");
        test("bne (not supported) -> 0", "000101", "0000000000");

        if errors = 0 then
            report "MAINDEC: ALL TESTS PASSED";
        else
            report "MAINDEC: " & integer'image(errors) & " TEST(S) FAILED" severity error;
        end if;
        wait;
    end process;

end sim;
