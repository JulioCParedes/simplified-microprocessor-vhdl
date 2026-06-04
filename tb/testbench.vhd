library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity testbench is
end entity testbench;

architecture sim of testbench is

    signal clk : std_logic := '0';
    signal rst : std_logic := '1';

    signal dat : std_logic_vector(7 downto 0);
    signal dir : std_logic_vector(7 downto 0);
    signal r_w : std_logic;

    -- RAM initialization signals.
    signal init_en   : std_logic := '0';
    signal init_we   : std_logic := '0';
    signal init_addr : std_logic_vector(7 downto 0) := (others => '0');
    signal init_data : std_logic_vector(7 downto 0) := (others => '0');

begin

    clk <= not clk after 5 ns;

    DUT : entity work.design
        port map (
            clk => clk,
            rst => rst,
            dat => dat,
            dir => dir,
            r_w => r_w
        );

    MEM : entity work.ram
        port map (
            clk       => clk,
            addr      => dir,
            r_w       => r_w,
            dat       => dat,
            init_en   => init_en,
            init_we   => init_we,
            init_addr => init_addr,
            init_data => init_data
        );

    stim : process

        -- Synchronous RAM initialization write.
        procedure wr(
            addr : std_logic_vector(7 downto 0);
            data : std_logic_vector(7 downto 0)
        ) is
        begin
            init_addr <= addr;
            init_data <= data;
            init_we   <= '1';

            wait until rising_edge(clk);

            init_we <= '0';
            wait for 1 ns;
        end procedure;

    begin

        -- Keep the processor in reset while memory is initialized.
        rst     <= '1';
        init_en <= '1';

        -- Program memory.
        wr(x"00", x"00");
        wr(x"01", x"10");  -- LD A, (10)

        wr(x"02", x"03");
        wr(x"03", x"11");  -- ADD A, (11)

        wr(x"04", x"04");
        wr(x"05", x"12");  -- SUB A, (12)

        wr(x"06", x"02");
        wr(x"07", x"13");  -- AND A, (13)

        wr(x"08", x"05");
        wr(x"09", x"0C");  -- JZ 0C

        wr(x"0A", x"06");
        wr(x"0B", x"0E");  -- JMP 0E

        wr(x"0C", x"01");
        wr(x"0D", x"14");  -- LD (14), A

        wr(x"0E", x"07");
        wr(x"0F", x"07");  -- NOP, NOP

        -- Data memory.
        wr(x"10", x"05");
        wr(x"11", x"03");
        wr(x"12", x"01");
        wr(x"13", x"FF");
        wr(x"14", x"00");

        init_en <= '0';

        -- Leave a short margin before releasing reset.
        wait until rising_edge(clk);
        wait until rising_edge(clk);

        -- Run the processor.
        rst <= '0';

        wait for 550 ns;

        report "End of simulation" severity note;
        std.env.stop(0);

    end process;

end architecture sim;