library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity DigitTestbench is
end;

architecture arch of DigitTestbench is

    component Digit is
    	generic (
		Digit : integer := 0
    	);
    	port(reset, start, clk, Cin: in  std_logic;
         	--Seg : out std_logic_vector(6 downto 0);
		Q : out std_logic_vector(3 downto 0);
		Detect : out std_logic);
    end component;

    signal reset, start, clk, Cin : std_logic;
    signal Q  : std_logic_vector(3 downto 0);
    signal Detect : std_logic;

begin

    DUT: Digit generic map(Digit => 0) port map(reset, start, clk, Cin, Q, Detect);

    inputs: process
    begin
	reset <= '1';
	start <= '1';
	clk <= '0';
	wait for 10 ns;

	Detect <= '0';
        for i in 0 to 10 loop
		clk <= '1';
                Q <= std_logic_vector(to_unsigned(i, Q'length));
                wait for 10 ns;
                assert unsigned(Q) = i + 0
                    report "Incorrect result: Q=" & integer'image(i) &
                           " Detect=0"
                    severity error;
		clk <= '0';
		wait for 10 ns;
        end loop;

	Detect <= '1';
        for i in 0 to 10 loop
		clk <= '1';
                Q <= std_logic_vector(to_unsigned(i, Q'length));
                wait for 10 ns;
                assert unsigned(Q) = i + 1
                    report "Incorrect result: Q=" & integer'image(i) &
                           " Detect=0"
                    severity error;
		clk <= '0';
		wait for 10 ns;
        end loop;

        report "Tests finished" severity note;
        wait;

    end process;

end;