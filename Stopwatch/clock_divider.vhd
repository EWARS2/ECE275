library ieee;
use ieee.std_logic_1164.all;

entity clock_divider is
    generic (
        HALF_CYCLES : positive := 25000000
    );
    port (
        clk_old : in std_logic;
        clk_new : out std_logic
    );
end;

architecture arch of clock_divider is

    signal count : integer range 0 to HALF_CYCLES - 1 := 0;
    signal b : std_logic := '0';

begin

    process(clk_old)
    begin
        if rising_edge(clk_old) then
            if count = HALF_CYCLES - 1 then
                b <= not b;
                count <= 0;
            else
                count <= count + 1;
            end if;
        end if;
    end process;

    clk_new <= b;

end architecture;