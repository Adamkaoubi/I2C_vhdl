library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity I2C_CLK is
    generic(
        CLK_FREQ : integer := 50_000_000;
        I2C_FREQ : integer := 100_000
    );
    port(
        clk     : in  std_logic;
        reset   : in  std_logic;
        scl_out : out std_logic
    );
end I2C_CLK;

architecture Behavioral of I2C_CLK is
    constant DIVIDER : integer := CLK_FREQ / (I2C_FREQ * 2);
    signal cnt : integer range 0 to DIVIDER := 0;
    signal scl : std_logic := '1';
begin

    scl_out <= scl;

    process(clk, reset)
    begin
        if reset = '1' then
            cnt <= 0;
            scl <= '1';
        elsif rising_edge(clk) then
            if cnt = DIVIDER then
                cnt <= 0;
                scl <= not scl;
            else
                cnt <= cnt + 1;
            end if;
        end if;
    end process;

end Behavioral;
