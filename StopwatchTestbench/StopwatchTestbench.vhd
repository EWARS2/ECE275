library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity StopwatchTestbench is
end;

architecture arch of StopwatchTestbench is

component Stopwatch is
    	generic (
        	HALF_CYCLES : positive := 25000000
    	);
    	port (
	        reset, start, clk : in std_logic;
        	Seg0, Seg1 : out std_logic_vector(6 downto 0)
    	);
	end component;

    signal reset : std_logic := '1';
    signal start : std_logic := '0';
    signal clk   : std_logic := '0';

    signal Seg0, Seg1 : std_logic_vector(6 downto 0);

    constant CLK_PERIOD : time := 20 ns;
    constant HALF_CYCLES : positive := 5;
    constant COUNT_PERIOD : time := CLK_PERIOD * 2 * HALF_CYCLES;

    signal finished : boolean := false;

    -- Expected active-low 7-segment outputs
    type SegmentArray is array (0 to 9)
        of std_logic_vector(6 downto 0);

    constant Segments : SegmentArray := (
        "1000000",  -- 0
        "1111001",  -- 1
        "0100100",  -- 2
        "0110000",  -- 3
        "0011001",  -- 4
        "0010010",  -- 5
        "0000010",  -- 6
        "1111000",  -- 7
        "0000000",  -- 8
        "0010000"   -- 9
    );

begin

    DUT: Stopwatch
    	generic map(HALF_CYCLES => HALF_CYCLES)
    	port map(reset, start, clk, Seg0, Seg1);

    -- Generate 50 MHz clock
    clock_process: process
    begin
        while not finished loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;

        wait;
    end process;

    inputs: process

        -- Check both seven-segment outputs
        procedure CheckCount(expected : integer) is
        begin
            assert Seg0 = Segments(expected mod 10)
                report "Incorrect ones digit at count " &
                       integer'image(expected)
                severity error;

            assert Seg1 = Segments(expected / 10)
                report "Incorrect tens digit at count " &
                       integer'image(expected)
                severity error;
        end procedure;

    begin

        -- Test initial reset
        reset <= '1';
        start <= '0';

        wait for COUNT_PERIOD + CLK_PERIOD;

        CheckCount(0);

        -- Release reset and begin counting
        reset <= '0';
        start <= '1';

        -- Test every count from 01 to 59
        for i in 1 to 59 loop

            wait for COUNT_PERIOD;

            CheckCount(i);

        end loop;

        -- Test rollover from 59 to 00
        wait for COUNT_PERIOD;

        CheckCount(0);

        -- Count from 00 to 15
        for i in 1 to 15 loop

            wait for COUNT_PERIOD;

            CheckCount(i);

        end loop;

        -- Pause at 15
        start <= '0';

        for i in 1 to 3 loop

            wait for COUNT_PERIOD;

            CheckCount(15);

        end loop;

        -- Resume counting
        start <= '1';

        for i in 16 to 20 loop

            wait for COUNT_PERIOD;

            CheckCount(i);

        end loop;

        -- Reset while counting
        reset <= '1';

        wait for COUNT_PERIOD;

        CheckCount(0);

        -- Release reset and count again
        reset <= '0';

        for i in 1 to 5 loop

            wait for COUNT_PERIOD;

            CheckCount(i);

        end loop;

        -- Pause at 05
        start <= '0';

        wait for COUNT_PERIOD;

        CheckCount(5);

        -- Reset while paused
        reset <= '1';

        wait for COUNT_PERIOD;

        CheckCount(0);

        -- Release reset while paused
        reset <= '0';

        wait for COUNT_PERIOD;

        CheckCount(0);

        -- End simulation
        report "Stopwatch testbench completed."
            severity note;

        finished <= true;

        wait;

    end process;

end architecture;