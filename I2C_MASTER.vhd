library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity I2C_MASTER is
    generic(
        CLK_FREQ : integer := 50_000_000;
        I2C_FREQ : integer := 100_000
    );
    port(
        clk       : in  std_logic;
        reset     : in  std_logic;

        start     : in  std_logic;
        dev_addr  : in  std_logic_vector(6 downto 0);
        rw        : in  std_logic;
        data_in   : in  std_logic_vector(7 downto 0);
        data_out  : out std_logic_vector(7 downto 0);

        busy      : out std_logic;
        done      : out std_logic;
        ack_error : out std_logic;

        scl       : out std_logic;
        sda       : inout std_logic
    );
end I2C_MASTER;

architecture Structural of I2C_MASTER is

    signal sda_out_sig : std_logic;
    signal sda_oe_sig  : std_logic;
    signal scl_sig     : std_logic;

begin

    ---------------------------------------------------------------------
    -- Clock generator
    ---------------------------------------------------------------------
    CLK_GEN: entity work.I2C_CLK
        generic map(
            CLK_FREQ => CLK_FREQ,
            I2C_FREQ => I2C_FREQ
        )
        port map(
            clk     => clk,
            reset   => reset,
            scl_out => scl_sig
        );

    scl <= scl_sig;

    ---------------------------------------------------------------------
    -- FSM
    ---------------------------------------------------------------------
    FSM : entity work.I2C_FSM
        port map(
            clk       => clk,
            reset     => reset,
            scl       => scl_sig,
            start     => start,
            dev_addr  => dev_addr,
            rw        => rw,
            data_in   => data_in,
            data_out  => data_out,
            busy      => busy,
            done      => done,
            ack_error => ack_error,
            sda_out   => sda_out_sig,
            sda_oe    => sda_oe_sig
        );

    ---------------------------------------------------------------------
    -- Open-drain SDA
    ---------------------------------------------------------------------
    sda <= '0' when (sda_oe_sig = '1' and sda_out_sig = '0') else 'Z';

end Structural;
