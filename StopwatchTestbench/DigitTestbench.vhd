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
        port (
            reset, start, clk, Cin : in std_logic;
            Q : out std_logic_vector(3 downto 0);
            Detect : out std_logic
        );
    end component;

    constant DigitType : integer := 0;
    constant Modulus   : integer := 10 - 4 * DigitType;

    signal reset, start, clk, Cin : std_logic;
    signal Q : std_logic_vector(3 downto 0);
    signal Detect : std_logic;

begin

    DUT: Digit
        generic map(Digit => DigitType)
        port map(reset, start, clk, Cin, Q, Detect);

    inputs: process

        variable Expected : integer := 0;
        variable ExpectedDetect : std_logic;

        -- Generate one complete clock cycle
        procedure Tick is
        begin
            clk <= '0';
            wait for 10 ns;

            clk <= '1';
            wait for 10 ns;

            clk <= '0';
            wait for 10 ns;
        end procedure;

    begin

        -- Initialize and reset register
        reset <= '1';
        start <= '0';
        clk   <= '0';
        Cin   <= '0';

        Tick;

        assert Q = "0000"
            report "Reset failed"
            severity error;

        assert Detect = '0'
            report "Carry asserted during reset"
            severity error;

        reset <= '0';
        start <= '1';
        wait for 10 ns;


        -- Test 1: Cin = 0, register should hold
        Cin <= '0';

        for i in 1 to 10 loop

            Tick;

            assert unsigned(Q) = Expected
                report "Hold failed"
                severity error;

            assert Detect = '0'
                report "Unexpected carry while holding"
                severity error;

        end loop;


        -- Test 2: Cin = 1, increment and rollover
        Cin <= '1';
        wait for 10 ns;

        for i in 1 to 2 * Modulus loop

            -- Determine expected carry BEFORE clock edge
            if Expected = Modulus - 1 then
                ExpectedDetect := '1';
            else
                ExpectedDetect := '0';
            end if;

            assert Detect = ExpectedDetect
                report "Incorrect carry at Q=" &
                       integer'image(Expected)
                severity error;

            -- Update expected register contents
            Expected := (Expected + 1) mod Modulus;

            Tick;

            assert unsigned(Q) = Expected
                report "Incorrect count: Expected=" &
                       integer'image(Expected) &
                       " Actual=" &
                       integer'image(to_integer(unsigned(Q)))
                severity error;

        end loop;


        -- Test 3: Cin = 0, hold a nonzero value
        Tick;
        Expected := (Expected + 1) mod Modulus;

        Cin <= '0';
        wait for 10 ns;

        for i in 1 to 10 loop

            Tick;

            assert unsigned(Q) = Expected
                report "Nonzero hold failed"
                severity error;

            assert Detect = '0'
                report "Unexpected carry while holding"
                severity error;

        end loop;


        -- Test 4: Pause counter with Cin = 1
        start <= '0';
        Cin   <= '1';

        for i in 1 to 10 loop

            Tick;

            assert unsigned(Q) = Expected
                report "Pause failed"
                severity error;

            assert Detect = '0'
                report "Unexpected carry while paused"
                severity error;

        end loop;


        -- Test 5: Resume counter
        start <= '1';

        for i in 1 to 2 * Modulus loop

            Expected := (Expected + 1) mod Modulus;

            Tick;

            assert unsigned(Q) = Expected
                report "Resume failed"
                severity error;

        end loop;


        -- Test 6: Reset counter again
        reset <= '1';

        Tick;

        assert Q = "0000"
            report "Final reset failed"
            severity error;

        assert Detect = '0'
            report "Carry asserted during reset"
            severity error;


        report "Tests finished" severity note;
        wait;

    end process;

end architecture;