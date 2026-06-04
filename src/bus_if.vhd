library ieee;
use ieee.std_logic_1164.all;

entity bus_if is
    port (
        rwaux   : in    std_logic;
        dat     : inout std_logic_vector(7 downto 0);
        dat_in  : out   std_logic_vector(7 downto 0);
        dat_out : in    std_logic_vector(7 downto 0)
    );
end entity bus_if;

architecture rtl of bus_if is
begin

    -- Drive the data bus only during write operations.
    dat <= dat_out when rwaux = '0' else (others => 'Z');

    -- Read the current value present on the data bus.
    dat_in <= dat;

end architecture rtl;