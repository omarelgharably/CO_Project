library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity aludec is
    port (
        funct      : in  std_logic_vector(5 downto 0);
        aluop      : in  std_logic_vector(1 downto 0);
        alucontrol : out std_logic_vector(3 downto 0)
    );
end aludec;

architecture behavioral of aludec is
begin

    process (funct, aluop)
    begin
        case aluop is
            when "00" =>
                alucontrol <= "0010";

            when "01" =>
                alucontrol <= "0110";

            when "10" =>
                case funct is
                    when "100000" => alucontrol <= "0010";
                    when "100010" => alucontrol <= "0110";
                    when "100100" => alucontrol <= "0000";
                    when "100101" => alucontrol <= "0001";
                    when "100111" => alucontrol <= "1100";
                    when "101010" => alucontrol <= "0111";
                    when others   => alucontrol <= "1111";
                end case;

            when others =>
                alucontrol <= "1111";
        end case;
    end process;

end behavioral;
