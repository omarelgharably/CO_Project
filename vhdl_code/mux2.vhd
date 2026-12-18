library ieee;
use ieee.std_logic_1164.all;

entity Mux2 is
    generic (
        n : integer := 8
    );
    port (
        I0, I1 : in  std_logic_vector(n-1 downto 0);
        S      : in  std_logic;
        y      : out std_logic_vector(n-1 downto 0)
    );
end Mux2;

architecture MuxArch of Mux2 is
begin
    y <= I1 when S = '1' else I0;
end MuxArch;
