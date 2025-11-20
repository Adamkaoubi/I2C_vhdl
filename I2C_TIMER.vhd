library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity I2C_TIMER is
    port(
        clk      : in  std_logic;
        reset    : in  std_logic;
        enable   : in  std_logic;
        done     : out std_logic
    );
end I2C_TIMER;

architecture Behavioral of I2C_TIMER is
    signal cnt : integer range 0 to 255 := 0;
begin

    done <= '1' when cnt = 255 else '0';

    process(clk, reset)
    begin
        if reset = '1' then
            cnt <= 0;
        elsif rising_edge(clk) then
            if enable = '1' then
                if cnt = 255 then
                    cnt <= 0;
                else
                    cnt <= cnt + 1;
                end if;
            else
                cnt <= 0;
            end if;
        end if;
    end process;

end Behavioral;
