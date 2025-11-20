library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity I2C_FSM is
    port(
        clk       : in  std_logic;
        reset     : in  std_logic;
        scl       : in  std_logic;

        start     : in  std_logic;
        dev_addr  : in  std_logic_vector(6 downto 0);
        rw        : in  std_logic;
        data_in   : in  std_logic_vector(7 downto 0);

        busy      : out std_logic;
        done      : out std_logic;
        ack_error : out std_logic;

        sda_out   : out std_logic;
        sda_oe    : out std_logic;

        data_out  : out std_logic_vector(7 downto 0)
    );
end I2C_FSM;

architecture Behavioral of I2C_FSM is

    type state_type is (
        IDLE,
        START_COND,
        SEND_ADDR,
        SEND_RW,
        ADDR_ACK,
        WRITE_BYTE,
        WRITE_ACK,
        READ_BYTE,
        READ_NACK,
        STOP_COND,
        FINISHED
    );

    signal state    : state_type := IDLE;
    signal bit_cnt  : integer range 0 to 7 := 7;

    signal sda_drive : std_logic := '1';
    signal sda_en    : std_logic := '0';

    signal rdata : std_logic_vector(7 downto 0) := (others => '0');

begin

    busy <= '1' when state /= IDLE else '0';
    done <= '1' when state = FINISHED else '0';
    sda_out <= sda_drive;
    sda_oe  <= sda_en;
    data_out <= rdata;

    -------------------------------------------------------------------------
    -- FSM operates on rising edge of SCL
    -------------------------------------------------------------------------
    process(clk, reset)
    begin
        if reset = '1' then
            state <= IDLE;
            sda_en <= '0';
            sda_drive <= '1';
            bit_cnt <= 7;

        elsif rising_edge(clk) then
            if scl = '1' then  -- sample on SCL rising
                case state is

                    ---------------------------------------------------------
                    when IDLE =>
                        if start = '1' then
                            sda_en    <= '1';
                            sda_drive <= '0';
                            state     <= START_COND;
                        end if;

                    ---------------------------------------------------------
                    when START_COND =>
                        bit_cnt <= 7;
                        state <= SEND_ADDR;

                    ---------------------------------------------------------
                    when SEND_ADDR =>
                        sda_en <= '1';
                        sda_drive <= dev_addr(bit_cnt);

                        if bit_cnt = 0 then
                            state <= SEND_RW;
                        else
                            bit_cnt <= bit_cnt - 1;
                        end if;

                    ---------------------------------------------------------
                    when SEND_RW =>
                        sda_drive <= rw;
                        state <= ADDR_ACK;

                    ---------------------------------------------------------
                    when ADDR_ACK =>
                        sda_en <= '0';
                        if sda_out = '1' then
                            ack_error <= '1';
                        end if;

                        bit_cnt <= 7;
                        sda_en <= '1';

                        if rw = '0' then
                            state <= WRITE_BYTE;
                        else
                            state <= READ_BYTE;
                        end if;

                    ---------------------------------------------------------
                    -- WRITE OPERATION
                    ---------------------------------------------------------
                    when WRITE_BYTE =>
                        sda_en    <= '1';
                        sda_drive <= data_in(bit_cnt);

                        if bit_cnt = 0 then
                            state <= WRITE_ACK;
                        else
                            bit_cnt <= bit_cnt - 1;
                        end if;

                    when WRITE_ACK =>
                        sda_en <= '0';
                        if sda_out = '1' then
                            ack_error <= '1';
                        end if;

                        state <= STOP_COND;

                    ---------------------------------------------------------
                    -- READ OPERATION
                    ---------------------------------------------------------
                    when READ_BYTE =>
                        sda_en <= '0';
                        rdata(bit_cnt) <= sda_out;

                        if bit_cnt = 0 then
                            state <= READ_NACK;
                        else
                            bit_cnt <= bit_cnt - 1;
                        end if;

                    when READ_NACK =>
                        sda_en    <= '1';
                        sda_drive <= '1';     -- send NACK
                        state <= STOP_COND;

                    ---------------------------------------------------------
                    when STOP_COND =>
                        sda_en    <= '1';
                        sda_drive <= '0';
                        state <= FINISHED;

                    when FINISHED =>
                        sda_drive <= '1';
                        sda_en    <= '1';
                        state <= IDLE;

                end case;
            end if;
        end if;
    end process;

end Behavioral;
