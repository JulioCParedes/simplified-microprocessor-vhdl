library ieee;
use ieee.std_logic_1164.all;

entity design is
    port (
        clk : in    std_logic;
        rst : in    std_logic;
        dat : inout std_logic_vector(7 downto 0);
        dir : out   std_logic_vector(7 downto 0);
        r_w : out   std_logic
    );
end entity design;

architecture structural of design is

    -- Internal registers.
    signal a       : std_logic_vector(7 downto 0);
    signal pc      : std_logic_vector(7 downto 0);
    signal carga_a : std_logic_vector(7 downto 0);
    signal carga_pc: std_logic_vector(7 downto 0);

    signal rdat_in : std_logic_vector(2 downto 0);
    signal operand : std_logic_vector(7 downto 0);

    -- Input mux signals with enable control.
    signal ir_d : std_logic_vector(2 downto 0);
    signal op_d : std_logic_vector(7 downto 0);

    -- Data bus signals.
    signal dat_in  : std_logic_vector(7 downto 0);
    signal dat_out : std_logic_vector(7 downto 0);
    signal rwaux   : std_logic;

    -- ALU signals.
    signal alu_sel : std_logic_vector(1 downto 0);
    signal alu_y   : std_logic_vector(7 downto 0);
    signal alu_z   : std_logic;

    -- Debug signals.
    signal dbg_state      : std_logic_vector(2 downto 0);
    signal dbg_next_state : std_logic_vector(2 downto 0);
    signal dbg_st_enter   : std_logic_vector(7 downto 0);

    -- Capture enables from the control unit.
    signal load_ir : std_logic;
    signal load_op : std_logic;

begin

    -- The accumulator is available as the output value for bus write operations.
    dat_out <= a;
    r_w     <= rwaux;

    -- Tri-state data bus interface.
    UBUS : entity work.bus_if
        port map (
            rwaux   => rwaux,
            dat     => dat,
            dat_in  => dat_in,
            dat_out => dat_out
        );

    -- ALU.
    UALU : entity work.alu
        port map (
            a   => a,
            b   => dat_in,
            sel => alu_sel,
            y   => alu_y,
            z   => alu_z
        );

    -- Keep the previous register value when capture is disabled.
    ir_d <= dat_in(2 downto 0) when load_ir = '1' else rdat_in;
    op_d <= dat_in              when load_op = '1' else operand;

    -- Internal registers.
    REG_A : entity work.regis
        generic map (
            N => 8
        )
        port map (
            clk => clk,
            rst => rst,
            d   => carga_a,
            q   => a
        );

    REG_PC : entity work.regis
        generic map (
            N => 8
        )
        port map (
            clk => clk,
            rst => rst,
            d   => carga_pc,
            q   => pc
        );

    REG_IR : entity work.regis
        generic map (
            N => 3
        )
        port map (
            clk => clk,
            rst => rst,
            d   => ir_d,
            q   => rdat_in
        );

    REG_OP : entity work.regis
        generic map (
            N => 8
        )
        port map (
            clk => clk,
            rst => rst,
            d   => op_d,
            q   => operand
        );

    -- Control unit.
    UCTRL : entity work.control_unit
        port map (
            clk     => clk,
            rst     => rst,

            a       => a,
            pc      => pc,
            instr   => rdat_in,
            dat_in  => dat_in,
            operand => operand,
            alu_y   => alu_y,

            carga_a  => carga_a,
            carga_pc => carga_pc,

            dir   => dir,
            rwaux => rwaux,

            alu_sel => alu_sel,

            load_ir => load_ir,
            load_op => load_op,

            state_code      => dbg_state,
            next_state_code => dbg_next_state,
            st_enter        => dbg_st_enter
        );

end architecture structural;