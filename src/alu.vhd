library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
    port (
        a   : in  std_logic_vector(7 downto 0);
        b   : in  std_logic_vector(7 downto 0);
        sel : in  std_logic_vector(1 downto 0);
        y   : out std_logic_vector(7 downto 0);
        z   : out std_logic
    );
end entity alu;

architecture comb of alu is
begin

    process(a, b, sel)
        variable ua  : unsigned(7 downto 0);
        variable ub  : unsigned(7 downto 0);
        variable res : std_logic_vector(7 downto 0);
    begin
        ua := unsigned(a);
        ub := unsigned(b);

        case sel is
            when "00" =>
                res := a and b;

            when "01" =>
                res := std_logic_vector(ua + ub);

            when "10" =>
                res := std_logic_vector(ua - ub);

            when others =>
                res := (others => '0');
        end case;

        y <= res;

        if res = x"00" then
            z <= '1';
        else
            z <= '0';
        end if;
    end process;

end architecture comb;