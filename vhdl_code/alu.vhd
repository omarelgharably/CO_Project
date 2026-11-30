-- ============================================================
-- alu.vhd
-- 32-bit MIPS ALU (CSE221 Major Task - Phase 1)
--
--   aluop  operation
--   0000   AND
--   0001   OR
--   0010   ADD
--   0110   SUB
--   1100   NOR
--   0111   SLT  (signed: 1 if data1 < data2, else 0)
--   other  dataout = 0
--
-- zflag = '1' when dataout is zero (used by beq in Phase 2)
-- ============================================================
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
    -- internal copy of the result, so it can be read to compute zflag
    signal result : std_logic_vector(31 downto 0);
begin

    -- Combinational process: re-evaluated whenever any input changes
    alu_proc : process (data1, data2, aluop)
    begin
        case aluop is
            when "0000" =>                                       -- AND
                result <= data1 and data2;

            when "0001" =>                                       -- OR
                result <= data1 or data2;

            when "0010" =>                                       -- ADD
                result <= std_logic_vector(signed(data1) + signed(data2));

            when "0110" =>                                       -- SUB
                result <= std_logic_vector(signed(data1) - signed(data2));

            when "1100" =>                                       -- NOR
                result <= data1 nor data2;

            when "0111" =>                                       -- SLT
                if signed(data1) < signed(data2) then
                    result <= x"00000001";
                else
                    result <= x"00000000";
                end if;

            when others =>                                       -- unused codes
                result <= (others => '0');
        end case;
    end process;

    -- Outputs
    dataout <= result;
    zflag   <= '1' when result = x"00000000" else '0';

end behavioral;
