library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity BcdTestbench is
end entity;

architecture arch of BcdTestbench is

    component BCD_Decode is
        port (
            I : in std_logic_vector(3 downto 0);
            F : out std_logic_vector(6 downto 0));
    end component;

    signal I : std_logic_vector(3 downto 0);
    signal F : std_logic_vector(6 downto 0);

begin

    DUT: BCD_Decode port map(I, F);

    inputs: process
        variable expected : std_logic_vector(6 downto 0);
    begin
        for j in 0 to 9 loop

            I <= std_logic_vector(to_unsigned(j, I'length));

            wait for 10 ns;

            -- Active-low, GFEDCBA
            case j is
                when 0 => expected := "1000000";
                when 1 => expected := "1111001";
                when 2 => expected := "0100100";
                when 3 => expected := "0110000";
                when 4 => expected := "0011001";
                when 5 => expected := "0010010";
                when 6 => expected := "0000010";
                when 7 => expected := "1111000";
                when 8 => expected := "0000000";
                when 9 => expected := "0010000";
                when others =>
                    expected := "XXXXXXX";
            end case;

            assert F = expected
                report "Incorrect output for input " &
                       integer'image(j) &
                       ", expected " &
                       std_logic'image(expected(6)) &
                       std_logic'image(expected(5)) &
                       std_logic'image(expected(4)) &
                       std_logic'image(expected(3)) &
                       std_logic'image(expected(2)) &
                       std_logic'image(expected(1)) &
                       std_logic'image(expected(0)) &
                       ", received " &
                       std_logic'image(F(6)) &
                       std_logic'image(F(5)) &
                       std_logic'image(F(4)) &
                       std_logic'image(F(3)) &
                       std_logic'image(F(2)) &
                       std_logic'image(F(1)) &
                       std_logic'image(F(0))
                severity error;

        end loop;

        report "Tests finished" severity note;
        wait;
    end process;

end architecture;