library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ram is
    port (
        clk       : in    std_logic;
        addr      : in    std_logic_vector(7 downto 0);
        r_w       : in    std_logic;
        dat       : inout std_logic_vector(7 downto 0);

        -- Testbench initialization interface.
        init_en   : in    std_logic := '0';
        init_we   : in    std_logic := '0';
        init_addr : in    std_logic_vector(7 downto 0) := (others => '0');
        init_data : in    std_logic_vector(7 downto 0) := (others => '0')
    );
end entity ram;

architecture beh of ram is

    type ram_t is array (0 to 255) of std_logic_vector(7 downto 0);
    signal mem : ram_t := (others => (others => '0'));

begin

    process(clk)
    begin
        if rising_edge(clk) then

            if r_w = '0' then
                mem(to_integer(unsigned(addr))) <= dat;
            end if;

            if init_en = '1' and init_we = '1' then
                mem(to_integer(unsigned(init_addr))) <= init_data;
            end if;

        end if;
    end process;

    dat <= mem(to_integer(unsigned(addr))) when r_w = '1' else (others => 'Z');

end architecture beh;