library ieee;
use ieee.std_logic_1164.all;

entity Stopwatch is
    generic (
        HALF_CYCLES : positive := 25000000
    );
    port (
        reset, start, clk : in std_logic;
        Seg0, Seg1 : out std_logic_vector(6 downto 0)
    );
end;

architecture arch of Stopwatch is

    component clock_divider is
        generic (
            HALF_CYCLES : positive := 25000000
        );
        port (
            clk_old : in std_logic;
            clk_new : out std_logic
        );
    end component;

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

    component BCD_Decode is
        port (
            I : in std_logic_vector(3 downto 0);
            F : out std_logic_vector(6 downto 0)
        );
    end component;

    signal Q0, Q1 : std_logic_vector(3 downto 0);
    signal Carry : std_logic;
    signal Hz1 : std_logic;
    signal Discard : std_logic;

begin

    stage0: clock_divider
        generic map(HALF_CYCLES => HALF_CYCLES)
        port map(clk, Hz1);

    stage1: Digit
        generic map(Digit => 0)
        port map(reset, start, Hz1, '1', Q0, Carry);

    stage2: BCD_Decode
        port map(Q0, Seg0);

    stage3: Digit
        generic map(Digit => 1)
        port map(reset, start, Hz1, Carry, Q1, Discard);

    stage4: BCD_Decode
        port map(Q1, Seg1);

end architecture;