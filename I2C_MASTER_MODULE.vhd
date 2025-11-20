library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity I2C_MASTER_MODULE is
    port(
        clk   : in  std_logic;
        reset : in  std_logic;

        start     : in  std_logic;
        address   : in  std_logic_vector(6 downto 0);
        rw        : in  std_logic;
        data_in   : in  std_logic_vector(7 downto 0);
        data_out  : out std_logic_vector(7 downto 0);
        busy      : out std_logic;
        done      : out std_logic;

        scl       : out std_logic;
        sda       : inout std_logic
    );
end I2C_MASTER_MODULE;

architecture Behavioral of I2C_MASTER_MODULE is
    signal ack_error_sig : std_logic;
begin

    I2C: entity work.I2C_MASTER
        port map(
            clk       => clk,
            reset     => reset,
            start     => start,
            dev_addr  => address,
            rw        => rw,
            data_in   => data_in,
            data_out  => data_out,
            busy      => busy,
            done      => done,
            ack_error => ack_error_sig,
            scl       => scl,
            sda       => sda
        );

end Behavioral;
