library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MUXTestbench is
end;

architecture arch of MUXTestbench is

    component Mux2to1 is
    port (
        S   : in  std_logic;
        I0, I1 : in std_logic_vector(3 downto 0);
        Y   : out std_logic_vector(3 downto 0)
    );
    end component;

    signal S : std_logic;
    signal I0, I1, Y :
        std_logic_vector(3 downto 0);

begin

    DUT: Mux2to1 port map(S, I0, I1, Y);

    inputs: process
    begin

        I0 <= "0101";
        I1 <= "1010";

        S <= '0';
        wait for 10 ns;
        assert Y = I0
            report "Incorrect result for I0"
            severity error;

        S <= '1';
        wait for 10 ns;
        assert Y = I1
            report "Incorrect result for I1"
            severity error;

        report "Tests finished" severity note;
        wait;

    end process;

end;