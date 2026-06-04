library ieee;
use ieee.std_logic_1164.all;

entity regis is
    generic (
        N : positive := 8  -- Default width. Can be changed to reuse the register with other data sizes.
    );
    port (
        clk : in  std_logic;
        rst : in  std_logic;
        d   : in  std_logic_vector(N - 1 downto 0);
        q   : out std_logic_vector(N - 1 downto 0)
    );
end entity regis;

architecture rtl of regis is
    signal r : std_logic_vector(N - 1 downto 0) := (others => '0');
begin

    q <= r;

    process(clk, rst)
    begin
        if rst = '1' then
            r <= (others => '0');
        elsif rising_edge(clk) then
            r <= d;
        end if;
    end process;

end architecture rtl;