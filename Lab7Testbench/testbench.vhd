library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity testbench is
end;

architecture arch of testbench is

    component Lab7 is
    port (
        Reset, Clock  : in  std_logic;
        Q : out std_logic_vector(2 downto 0)
    );
    end component;

    signal Reset, Clock : std_logic;
    signal Q : std_logic_vector(2 downto 0);

begin

    DUT: Lab7 port map(Reset, Clock, Q);
    inputs: process

    begin
	Reset <= '0';
	Clock <= '1';
	wait for 10 ns;
	Reset <= '1';

        for i in 1 to 100 loop
		Clock <= '0';
		wait for 10 ns;
		Clock <= '1';
		wait for 10 ns;
        end loop;


        report "Test done. Note this one requires manual inspection!" severity note;
        wait;

    end process;

end architecture;