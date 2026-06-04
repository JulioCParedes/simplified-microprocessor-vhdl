library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity control_unit is
    port (
        clk     : in  std_logic;
        rst     : in  std_logic;

        a       : in  std_logic_vector(7 downto 0);
        pc      : in  std_logic_vector(7 downto 0);
        instr   : in  std_logic_vector(2 downto 0);
        dat_in  : in  std_logic_vector(7 downto 0);
        operand : in  std_logic_vector(7 downto 0);
        alu_y   : in  std_logic_vector(7 downto 0);

        carga_a  : out std_logic_vector(7 downto 0);
        carga_pc : out std_logic_vector(7 downto 0);

        dir   : out std_logic_vector(7 downto 0);
        rwaux : out std_logic;

        alu_sel : out std_logic_vector(1 downto 0);

        -- Capture enables for the instruction and operand registers.
        load_ir : out std_logic;
        load_op : out std_logic;

        -- Debug signals.
        state_code      : out std_logic_vector(2 downto 0);
        next_state_code : out std_logic_vector(2 downto 0);
        st_enter        : out std_logic_vector(7 downto 0)
    );
end entity control_unit;

architecture fsm of control_unit is

    type state_t is (
        inicial,
        busqueda,
        ejec,
        ldxxa,
        ldaxx,
        anda,
        adda,
        suba
    );

    signal st      : state_t := inicial;
    signal st_nxt  : state_t := inicial;
    signal st_prev : state_t := inicial;

    function inc1(v : std_logic_vector(7 downto 0)) return std_logic_vector is
    begin
        return std_logic_vector(unsigned(v) + 1);
    end function;

    function code_of(s : state_t) return std_logic_vector is
    begin
        case s is
            when inicial  => return "000";
            when busqueda => return "001";
            when ejec     => return "010";
            when ldaxx    => return "011";
            when ldxxa    => return "100";
            when anda     => return "101";
            when adda     => return "110";
            when suba     => return "111";
        end case;
    end function;

    function onehot_of(s : state_t) return std_logic_vector is
        variable v : std_logic_vector(7 downto 0) := (others => '0');
    begin
        case s is
            when inicial  => v(0) := '1';
            when busqueda => v(1) := '1';
            when ejec     => v(2) := '1';
            when ldaxx    => v(3) := '1';
            when ldxxa    => v(4) := '1';
            when anda     => v(5) := '1';
            when adda     => v(6) := '1';
            when suba     => v(7) := '1';
        end case;

        return v;
    end function;

begin

    -- State register.
    process(clk, rst)
    begin
        if rst = '1' then
            st      <= inicial;
            st_prev <= inicial;
        elsif rising_edge(clk) then
            st_prev <= st;
            st      <= st_nxt;
        end if;
    end process;

    -- Next-state logic.
    process(st, instr)
    begin
        st_nxt <= st;

        case st is
            when inicial =>
                st_nxt <= busqueda;

            when busqueda =>
                if instr = "111" then
                    st_nxt <= busqueda;
                else
                    st_nxt <= ejec;
                end if;

            when ejec =>
                case instr is
                    when "000" =>
                        st_nxt <= ldaxx;

                    when "001" =>
                        st_nxt <= ldxxa;

                    when "010" =>
                        st_nxt <= anda;

                    when "011" =>
                        st_nxt <= adda;

                    when "100" =>
                        st_nxt <= suba;

                    when others =>
                        st_nxt <= busqueda;
                end case;

            when others =>
                st_nxt <= busqueda;
        end case;
    end process;

    -- Control signal generation.
    process(st, st_nxt, a, pc, instr, dat_in, operand, alu_y)
        variable v_a       : std_logic_vector(7 downto 0);
        variable v_pc      : std_logic_vector(7 downto 0);
        variable v_dir     : std_logic_vector(7 downto 0);
        variable v_rw      : std_logic;
        variable v_sel     : std_logic_vector(1 downto 0);
        variable v_load_ir : std_logic;
        variable v_load_op : std_logic;
    begin
        v_a       := a;
        v_pc      := pc;
        v_dir     := pc;
        v_rw      := '1';
        v_sel     := "00";
        v_load_ir := '0';
        v_load_op := '0';

        case st is
            when inicial =>
                v_a   := (others => '0');
                v_pc  := (others => '0');
                v_dir := pc;
                v_rw  := '1';

            when busqueda =>
                v_pc      := inc1(pc);
                v_dir     := pc;
                v_rw      := '1';
                v_load_ir := '1';

            when ejec =>
                v_dir     := pc;
                v_rw      := '1';
                v_load_op := '1';

                if instr = "101" then
                    if a = x"00" then
                        v_pc := dat_in;
                    else
                        v_pc := inc1(pc);
                    end if;
                elsif instr = "110" then
                    v_pc := dat_in;
                end if;

            when ldaxx =>
                v_dir := operand;
                v_rw  := '1';
                v_a   := dat_in;
                v_pc  := inc1(pc);

            when ldxxa =>
                v_dir := operand;
                v_rw  := '0';
                v_a   := a;
                v_pc  := inc1(pc);

            when anda =>
                v_dir := operand;
                v_rw  := '1';
                v_sel := "00";
                v_a   := alu_y;
                v_pc  := inc1(pc);

            when adda =>
                v_dir := operand;
                v_rw  := '1';
                v_sel := "01";
                v_a   := alu_y;
                v_pc  := inc1(pc);

            when suba =>
                v_dir := operand;
                v_rw  := '1';
                v_sel := "10";
                v_a   := alu_y;
                v_pc  := inc1(pc);
        end case;

        carga_a  <= v_a;
        carga_pc <= v_pc;

        dir     <= v_dir;
        rwaux   <= v_rw;
        alu_sel <= v_sel;

        load_ir <= v_load_ir;
        load_op <= v_load_op;

        state_code      <= code_of(st);
        next_state_code <= code_of(st_nxt);
    end process;

    -- Pulse generated when the control unit enters a new state.
    process(clk, rst)
    begin
        if rst = '1' then
            st_enter <= (others => '0');
        elsif rising_edge(clk) then
            if st /= st_prev then
                st_enter <= onehot_of(st);
            else
                st_enter <= (others => '0');
            end if;
        end if;
    end process;

end architecture fsm;