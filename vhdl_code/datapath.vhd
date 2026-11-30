library ieee;
use ieee.std_logic_1164.all;

entity datapath is
    port (
        clk          : in  std_logic;
        reset        : in  std_logic;
        instr        : in  std_logic_vector(31 downto 0);
        aluoperation : in  std_logic_vector(3 downto 0);
        regwrite     : in  std_logic;
        zero         : out std_logic;
        aluout       : out std_logic_vector(31 downto 0)
    );
end datapath;

architecture rtl of datapath is

    component registerfile is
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

    component alu is
        port (
            data1   : in  std_logic_vector(31 downto 0);
            data2   : in  std_logic_vector(31 downto 0);
            aluop   : in  std_logic_vector(3 downto 0);
            dataout : out std_logic_vector(31 downto 0);
            zflag   : out std_logic
        );
    end component;

    signal rs, rt, rd : std_logic_vector(4 downto 0);
    signal rf_data1   : std_logic_vector(31 downto 0);
    signal rf_data2   : std_logic_vector(31 downto 0);
    signal alu_result : std_logic_vector(31 downto 0);

begin

    rs <= instr(25 downto 21);
    rt <= instr(20 downto 16);
    rd <= instr(15 downto 11);

    rf: registerfile
        port map (
            clk        => clk,
            write_ena  => regwrite,
            read_sel1  => rs,
            read_sel2  => rt,
            write_sel  => rd,
            write_data => alu_result,
            data1      => rf_data1,
            data2      => rf_data2
        );

    u_alu: alu
        port map (
            data1   => rf_data1,
            data2   => rf_data2,
            aluop   => aluoperation,
            dataout => alu_result,
            zflag   => zero
        );

    aluout <= alu_result;

end rtl;