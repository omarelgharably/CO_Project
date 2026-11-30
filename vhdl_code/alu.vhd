library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
    port (
        data1   : in  std_logic_vector(31 downto 0);
        data2   : in  std_logic_vector(31 downto 0);
        aluop   : in  std_logic_vector(3 downto 0);
        dataout : out std_logic_vector(31 downto 0);
        zflag   : out std_logic
    );
end alu;

architecture behavioral of alu is
    signal result : std_logic_vector(31 downto 0);
begin

    alu_proc : process (data1, data2, aluop)
    begin
        case aluop is
            when "0000" =>
                result <= data1 and data2;

            when "0001" =>
                result <= data1 or data2;

            when "0010" =>
                result <= std_logic_vector(signed(data1) + signed(data2));

            when "0110" =>
                result <= std_logic_vector(signed(data1) - signed(data2));

            when "1100" =>
                result <= data1 nor data2;

            when "0111" =>
                if signed(data1) < signed(data2) then
                    result <= x"00000001";
                else
                    result <= x"00000000";
                end if;

            when others =>
                result <= (others => '0');
        end case;
    end process;

    dataout <= result;
    zflag   <= '1' when result = x"00000000" else '0';

end behavioral;
