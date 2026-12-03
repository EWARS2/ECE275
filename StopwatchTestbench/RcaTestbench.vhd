library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity RcaTestbench is
end;

architecture arch of RcaTestbench is

    component RCA is
    port(A : in  std_logic_vector(3 downto 0);
			B : in std_logic;
         Sum : out std_logic_vector(3 downto 0));
    end component;

    signal A : std_logic_vector(3 downto 0);
    signal B  : std_logic;
    signal Sum  : std_logic_vector(3 downto 0);

begin

    DUT: RCA port map(A, B, Sum);

    inputs: process
    begin

	B <= '0';
        for i in 0 to 15 loop

                A <= std_logic_vector(to_unsigned(i, A'length));

                wait for 10 ns;

                assert unsigned(Sum) = i + 0
                    report "Incorrect result: A=" & integer'image(i) &
                           " B=0"
                    severity error;

        end loop;

	B <= '1';
        for i in 0 to 15 loop

                A <= std_logic_vector(to_unsigned(i, A'length));

                wait for 10 ns;

                assert unsigned(Sum) = i + 1
                    report "Incorrect result: A=" & integer'image(i) &
                           " B=1"
                    severity error;

        end loop;	

        report "Tests finished" severity note;
        wait;

    end process;

end;