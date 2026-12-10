library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity RegNTestbench is
end;

architecture arch of RegNTestbench is

    component RegN is
        generic (N : integer := 4);
        port(clock, reset, load : in std_logic;
             D : in std_logic_vector(N-1 downto 0);
             Q : out std_logic_vector(N-1 downto 0));
    end component;

    constant N : integer := 4;

    signal clock : std_logic := '0';
    signal reset : std_logic := '0';
    signal load  : std_logic := '0';

    signal D : std_logic_vector(N-1 downto 0)
        := (others => '0');
    signal Q : std_logic_vector(N-1 downto 0);

    signal finished : boolean := false;

begin

    DUT: RegN
        generic map(N => N)
        port map(clock, reset, load, D, Q);

    -- Generate a 100 MHz clock
    clock_process: process
    begin
        while not finished loop
            clock <= '0';
            wait for 5 ns;
            clock <= '1';
            wait for 5 ns;
        end loop;

        wait;
    end process;

    inputs: process
    begin

        -- Test initial reset
        reset <= '0';
        load  <= '0';

        wait for 10 ns;

        assert unsigned(Q) = 0
            report "Initial reset failed."
            severity error;

        -- Test loading every possible value
        reset <= '1';
        load  <= '1';

        for i in 0 to (2**N)-1 loop

            D <= std_logic_vector(to_unsigned(i, N));

            wait for 10 ns;

            assert unsigned(Q) = i
                report "Load failed for D=" &
                       integer'image(i)
                severity error;

        end loop;

        -- Test retaining the previous value
        load <= '0';

        for i in 0 to (2**N)-1 loop

            D <= std_logic_vector(to_unsigned(i, N));

            wait for 10 ns;

            assert unsigned(Q) = (2**N)-1
                report "Register failed to retain value."
                severity error;

        end loop;

        -- Test synchronous reset
        reset <= '0';

        wait for 2 ns;

        assert unsigned(Q) = (2**N)-1
            report "Reset occurred before rising edge."
            severity error;

        wait for 8 ns;

        assert unsigned(Q) = 0
            report "Synchronous reset failed."
            severity error;

        -- Test reset priority over load
        reset <= '0';
        load  <= '1';
        D     <= (others => '1');

        wait for 10 ns;

        assert unsigned(Q) = 0
            report "Reset did not take priority over load."
            severity error;

        -- Test loading after reset is released
        reset <= '1';

        wait for 10 ns;

        assert unsigned(Q) = (2**N)-1
            report "Load after reset failed."
            severity error;

        report "RegN testing complete."
            severity note;

        finished <= true;

        wait;

    end process;

end;