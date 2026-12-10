library ieee;
use ieee.std_logic_1164.all;

entity ClockDividerTestbench is
end;

architecture arch of ClockDividerTestbench is

    component clock_divider is
        generic (
            HALF_CYCLES : positive := 25000000
        );
        port (
            clk_old : in std_logic;
            clk_new : out std_logic
        );
    end component;

    constant CLK_PERIOD : time := 20 ns;
    constant HALF_CYCLES : positive := 5;

    signal clk_old : std_logic := '0';
    signal clk_new : std_logic;

    signal finished : boolean := false;

begin

    DUT: clock_divider
        generic map(HALF_CYCLES => HALF_CYCLES)
        port map(clk_old, clk_new);

    -- Generate a 50 MHz clock
    clock_process: process
    begin
        while not finished loop
            clk_old <= '0';
            wait for CLK_PERIOD / 2;

            clk_old <= '1';
            wait for CLK_PERIOD / 2;
        end loop;

        wait;
    end process;

    inputs: process

        variable expected : std_logic := '0';

    begin

        -- Verify initial output
        wait for 1 ns;

        assert clk_new = '0'
            report "Incorrect initial clock output."
            severity error;

        -- Test four transitions (two complete periods)
        for i in 1 to 4 loop

            for j in 1 to HALF_CYCLES loop

                wait until rising_edge(clk_old);

                -- Allow signal assignments to propagate
                wait for 1 ns;

                if j = HALF_CYCLES then
                    expected := not expected;
                end if;

                assert clk_new = expected
                    report "Incorrect clock output: Transition=" &
                           integer'image(i) & " Cycle=" &
                           integer'image(j)
                    severity failure;

            end loop;

            report "Clock transition " &
                   integer'image(i) &
                   " successful."
                severity note;

        end loop;

        report "Clock divider testing complete."
            severity note;

        finished <= true;

        wait;

    end process;

end architecture;