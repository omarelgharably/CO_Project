library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity maindec is
    port (
        op       : in  std_logic_vector(5 downto 0);
        regwrite : out std_logic;
        regdst   : out std_logic;
        alusrc   : out std_logic;
        branch   : out std_logic;
        memread  : out std_logic;
        memwrite : out std_logic;
        memtoreg : out std_logic;
        jump     : out std_logic;
        aluop    : out std_logic_vector(1 downto 0)
    );
end maindec;

architecture behavioral of maindec is
begin

    process (op)
    begin
        regwrite <= '0';
        regdst   <= '0';
        alusrc   <= '0';
        branch   <= '0';
        memread  <= '0';
        memwrite <= '0';
        memtoreg <= '0';
        jump     <= '0';
        aluop    <= "00";

        case op is
            when "000000" =>
                regwrite <= '1';
                regdst   <= '1';
                aluop    <= "10";

            when "100011" =>
                regwrite <= '1';
                alusrc   <= '1';
                memread  <= '1';
                memtoreg <= '1';

            when "101011" =>
                alusrc   <= '1';
                memwrite <= '1';

            when "000100" =>
                branch   <= '1';
                aluop    <= "01";

            when "001000" =>
                regwrite <= '1';
                alusrc   <= '1';

            when "000010" =>
                jump     <= '1';

            when others =>
                null;
        end case;
    end process;

end behavioral;
