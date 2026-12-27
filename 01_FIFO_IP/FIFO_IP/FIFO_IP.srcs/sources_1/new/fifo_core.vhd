
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity fifo_core is
    Port (
        clk       : in  STD_LOGIC;
        rst_n     : in  STD_LOGIC;

        -- Write interface
        wr_en     : in  STD_LOGIC;
        wr_data   : in  STD_LOGIC_VECTOR(31 downto 0);

        -- Read interface
        rd_en     : in  STD_LOGIC;
        rd_data   : out STD_LOGIC_VECTOR(31 downto 0);

        -- FIFO status
        full      : out STD_LOGIC;
        empty     : out STD_LOGIC;
        level     : out STD_LOGIC_VECTOR(5 downto 0);

        -- Error flags
        overflow  : out STD_LOGIC;
        underflow : out STD_LOGIC
    );
end fifo_core;

architecture Behavioral of fifo_core is

    constant DATA_WIDTH : integer := 32;
    constant FIFO_DEPTH : integer := 32;

    -- FIFO memory: 32 words x 32 bits
    type fifo_mem_type is array (0 to FIFO_DEPTH - 1)
        of STD_LOGIC_VECTOR(DATA_WIDTH - 1 downto 0);

    signal fifo_mem : fifo_mem_type;

    -- Read and write pointers
    signal rd_ptr : integer range 0 to FIFO_DEPTH - 1 := 0;
    signal wr_ptr : integer range 0 to FIFO_DEPTH - 1 := 0;

    -- Number of stored elements
    signal level_count : integer range 0 to FIFO_DEPTH := 0;

    -- Registered read data
    signal rd_data_reg : STD_LOGIC_VECTOR(DATA_WIDTH - 1 downto 0)
                         := (others => '0');

    -- Sticky error flags
    signal overflow_reg  : STD_LOGIC := '0';
    signal underflow_reg : STD_LOGIC := '0';

begin

    ------------------------------------------------
    -- Output assignments
    ------------------------------------------------

    full      <= '1' when level_count = FIFO_DEPTH else '0';
    empty     <= '1' when level_count = 0 else '0';

    level     <= STD_LOGIC_VECTOR(
                     TO_UNSIGNED(level_count, 6)
                 );

    rd_data   <= rd_data_reg;

    overflow  <= overflow_reg;
    underflow <= underflow_reg;


    ------------------------------------------------
    -- FIFO controller
    ------------------------------------------------

    process(clk, rst_n)

        variable do_write : boolean;
        variable do_read  : boolean;

    begin

        if rst_n = '0' then

            rd_ptr        <= 0;
            wr_ptr        <= 0;
            level_count   <= 0;

            rd_data_reg   <= (others => '0');

            overflow_reg  <= '0';
            underflow_reg <= '0';

        elsif rising_edge(clk) then

            -- Default: no operation
            do_write := false;
            do_read  := false;

            ----------------------------------------
            -- Determine accepted operations
            ----------------------------------------

            if wr_en = '1' and rd_en = '1' then

                if level_count = 0 then

                    -- EMPTY: accept write only
                    do_write := true;
                    underflow_reg <= '1';

                else

                    -- Normal or FULL:
                    -- accept both read and write
                    do_write := true;
                    do_read  := true;

                end if;

            elsif wr_en = '1' then

                if level_count = FIFO_DEPTH then
                    -- FULL: reject write
                    overflow_reg <= '1';
                else
                    do_write := true;
                end if;

            elsif rd_en = '1' then

                if level_count = 0 then
                    -- EMPTY: reject read
                    underflow_reg <= '1';
                else
                    do_read := true;
                end if;

            end if;


            ----------------------------------------
            -- Perform write operation
            ----------------------------------------

            if do_write then

                fifo_mem(wr_ptr) <= wr_data;

                if wr_ptr = FIFO_DEPTH - 1 then
                    wr_ptr <= 0;
                else
                    wr_ptr <= wr_ptr + 1;
                end if;

            end if;


            ----------------------------------------
            -- Perform read operation
            ----------------------------------------

            if do_read then

                rd_data_reg <= fifo_mem(rd_ptr);

                if rd_ptr = FIFO_DEPTH - 1 then
                    rd_ptr <= 0;
                else
                    rd_ptr <= rd_ptr + 1;
                end if;

            end if;


            ----------------------------------------
            -- Update FIFO level
            ----------------------------------------

            if do_write and not do_read then

                level_count <= level_count + 1;

            elsif do_read and not do_write then

                level_count <= level_count - 1;

            end if;

        end if;

    end process;

end Behavioral;
