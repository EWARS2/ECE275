library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity HATestbench is
end;

architecture arch of HATestbench is

    component HA is
        port(A, B : in std_logic;
             Sum, Cout : out std_logic);
    end component;

    signal A, B, Sum, Cout : std_logic;
    signal Result : std_logic_vector(1 downto 0);

begin

    DUT: HA port map(A, B, Sum, Cout);

    Result <= Cout & Sum;

    inputs: process
    begin

        for i in 0 to 1 loop
            for j in 0 to 1 loop

                A <= std_logic'val(i + 2);
                B <= std_logic'val(j + 2);

                wait for 10 ns;

                assert unsigned(Result) = i + j
                    report "Incorrect result: A=" &
                           integer'image(i) & " B=" &
                           integer'image(j)
                    severity error;

            end loop;
        end loop;

        report "HA testing complete."
            severity note;

        wait;

    end process;

end;
