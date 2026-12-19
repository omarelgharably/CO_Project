library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_controller is
end tb_controller;

architecture sim of tb_controller is
    signal op         : std_logic_vector(5 downto 0) := (others => '0');
    signal funct      : std_logic_vector(5 downto 0) := (others => '0');
    signal regwrite   : std_logic;
    signal regdst     : std_logic;
    signal alusrc     : std_logic;
    signal branch     : std_logic;
    signal memread    : std_logic;
    signal memwrite   : std_logic;
    signal memtoreg   : std_logic;
    signal jump       : std_logic;
    signal alucontrol : std_logic_vector(3 downto 0);
begin

    uut : entity work.controller
        port map (
            op         => op,
            funct      => funct,
            regwrite   => regwrite,
            regdst     => regdst,
            alusrc     => alusrc,
            branch     => branch,
            memread    => memread,
            memwrite   => memwrite,
            memtoreg   => memtoreg,
            jump       => jump,
            alucontrol => alucontrol
        );

    stim : process
        variable errors : integer := 0;

        procedure test(name     : string;
                       instr    : std_logic_vector(31 downto 0);
                       expected : std_logic_vector(11 downto 0)) is
            variable got : std_logic_vector(11 downto 0);
        begin
            op    <= instr(31 downto 26);
            funct <= instr(5 downto 0);
            wait for 10 ns;
            got := regwrite & regdst & alusrc & branch & memread & memwrite & memtoreg & jump & alucontrol;
            if got /= expected then
                report "FAIL: " & name severity error;
                errors := errors + 1;
            else
                report "PASS: " & name;
            end if;
        end procedure;

    begin
        test("addi $2,$0,5     (20020005)", x"20020005", "10100000" & "0010");
        test("or   $4,$7,$2    (00e22025)", x"00e22025", "11000000" & "0001");
        test("and  $5,$3,$4    (00642824)", x"00642824", "11000000" & "0000");
        test("add  $5,$5,$4    (00a42820)", x"00a42820", "11000000" & "0010");
        test("beq  $5,$7,end   (10a7000a)", x"10a7000a", "00010000" & "0110");
        test("slt  $4,$3,$4    (0064202a)", x"0064202a", "11000000" & "0111");
        test("sub  $7,$7,$2    (00e23822)", x"00e23822", "11000000" & "0110");
        test("sw   $7,68($3)   (ac670044)", x"ac670044", "00100100" & "0010");
        test("lw   $2,80($0)   (8c020050)", x"8c020050", "10101010" & "0010");
        test("j    end         (08000011)", x"08000011", "00000001" & "0010");
        test("R-type nor       (00e22027)", x"00e22027", "11000000" & "1100");

        if errors = 0 then
            report "CONTROLLER: ALL TESTS PASSED";
        else
            report "CONTROLLER: " & integer'image(errors) & " TEST(S) FAILED" severity error;
        end if;
        wait;
    end process;

end sim;
