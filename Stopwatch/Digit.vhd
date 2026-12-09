library ieee;
use ieee.std_logic_1164.all;

entity Digit is
    generic (
        Digit : integer := 0
    );
    port(reset, start, clk, Cin: in  std_logic;
         --Seg : out std_logic_vector(6 downto 0);
			Q : out std_logic_vector(3 downto 0);
			Detect : out std_logic);
end;

architecture arch of Digit is

	component RegN is
		generic (N: integer := 4);
		port (clock, reset, load : in std_logic;
				D : in std_logic_vector(N-1 downto 0);
				Q : out std_logic_vector(N-1 downto 0));
	end component;
	component RCA is
		 port(A : in  std_logic_vector(3 downto 0);
				B : in std_logic;
				Sum : out std_logic_vector(3 downto 0));
	end component;
	component MUX2to1 is
		 port (
			  S   : in  std_logic;
			  I0, I1 : in std_logic_vector(3 downto 0);
			  Y   : out std_logic_vector(3 downto 0));
	end component;
	 

    signal QQ, Sum, D : std_logic_vector(3 downto 0);
    signal Detects, ResetN : std_logic;

begin

    -- Convert active-high reset to active-low reset
    ResetN <= not reset;

    -- Store current digit
    stage0: RegN port map(clk, ResetN, start, D, QQ);

    -- Output current digit
    Q <= QQ;

    -- Detect rollover
    Detects <= '1' when
        Cin = '1' and (
            (Digit = 0 and QQ = "1001") or
            (Digit = 1 and QQ = "0101")
        )
    else '0';

    -- Carry output
    Detect <= Detects and start and not reset;

    -- Increment current digit
    stage2: RCA port map(QQ, Cin, Sum);

    -- Select incremented value or zero
    stage3: MUX2to1 port map(Detects, Sum, "0000", D);

end architecture;