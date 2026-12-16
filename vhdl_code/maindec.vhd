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
        memwrite : out std_logic;
        memtoreg : out std_logic;
        jump     : out std_logic;
        aluop    : out std_logic_vector(1 downto 0);
        btype    : out std_logic_vector(2 downto 0);
        jtype    : out std_logic_vector(1 downto 0);
        link     : out std_logic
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
        memwrite <= '0';
        memtoreg <= '0';
        jump     <= '0';
        aluop    <= "00";
        btype    <= "000";
        jtype    <= "00";
        link     <= '0';

        case op is
            when "000000" =>
                regwrite <= '1';
                regdst   <= '1';
                aluop    <= "10";

            when "100011" =>
                regwrite <= '1';
                alusrc   <= '1';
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

            when "010000" =>
                branch   <= '1';
                aluop    <= "01";
                btype    <= "001";

            when "010001" =>
                branch   <= '1';
                aluop    <= "01";
                btype    <= "010";

            when "010010" =>
                branch   <= '1';
                aluop    <= "01";
                btype    <= "011";

            when "010011" =>
                branch   <= '1';
                aluop    <= "01";
                btype    <= "100";

            when "010100" =>
                alusrc   <= '1';
                jump     <= '1';
                jtype    <= "01";

            when "010101" =>
                regwrite <= '1';
                alusrc   <= '1';
                jump     <= '1';
                jtype    <= "01";
                link     <= '1';

            when "010110" =>
                regwrite <= '1';
                regdst   <= '1';
                jump     <= '1';
                jtype    <= "10";
                link     <= '1';

            when "010111" =>
                regwrite <= '1';
                regdst   <= '1';
                memtoreg <= '1';

            when others =>
                null;
        end case;
    end process;

end behavioral;
