
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_fifo_core is
end tb_fifo_core;

architecture sim of tb_fifo_core is

    signal clk       : STD_LOGIC := '0';
    signal rst_n     : STD_LOGIC := '0';
    signal wr_en     : STD_LOGIC := '0';
    signal wr_data   : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal rd_en     : STD_LOGIC := '0';
    signal rd_data   : STD_LOGIC_VECTOR(31 downto 0);
    signal full      : STD_LOGIC;
    signal empty     : STD_LOGIC;
    signal level     : STD_LOGIC_VECTOR(5 downto 0);
    signal overflow  : STD_LOGIC;
    signal underflow : STD_LOGIC;

    constant CLK_PERIOD : time := 10 ns;

begin

    -- DUT
    uut : entity work.fifo_core
        port map (
            clk       => clk,
            rst_n     => rst_n,
            wr_en     => wr_en,
            wr_data   => wr_data,
            rd_en     => rd_en,
            rd_data   => rd_data,
            full      => full,
            empty     => empty,
            level     => level,
            overflow  => overflow,
            underflow => underflow
        );

    -- Clock
    clk <= not clk after CLK_PERIOD / 2;

    -- Test
    stimulus : process

        variable errors : integer := 0;

        procedure check (
            condition : boolean;
            message  : string
        ) is
        begin
            if not condition then
                errors := errors + 1;
                report "FAIL: " & message severity error;
            end if;
        end procedure;

        procedure write_fifo (
            data : STD_LOGIC_VECTOR(31 downto 0)
        ) is
        begin
            wr_data <= data;
            wr_en <= '1';

            wait until rising_edge(clk);
            wait for 1 ns;

            wr_en <= '0';
        end procedure;

        procedure read_fifo (
            expected : STD_LOGIC_VECTOR(31 downto 0)
        ) is
        begin
            rd_en <= '1';

            wait until rising_edge(clk);
            wait for 1 ns;

            check(rd_data = expected, "READ DATA ERROR");

            rd_en <= '0';
        end procedure;

    begin

        ------------------------------------------------
        -- TEST 1: RESET
        ------------------------------------------------
        report "TEST 1: RESET";

        rst_n <= '0';
        wait for 20 ns;
        rst_n <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        check(empty = '1', "RESET EMPTY ERROR");
        check(full = '0', "RESET FULL ERROR");
        check(unsigned(level) = 0, "RESET LEVEL ERROR");

        ------------------------------------------------
        -- TEST 2: NORMAL WRITE AND READ
        ------------------------------------------------
        report "TEST 2: NORMAL WRITE AND READ";

        write_fifo(x"11111111");
        write_fifo(x"22222222");
        write_fifo(x"33333333");

        check(unsigned(level) = 3, "WRITE LEVEL ERROR");

        read_fifo(x"11111111");
        read_fifo(x"22222222");
        read_fifo(x"33333333");

        check(empty = '1', "FIFO SHOULD BE EMPTY");

        ------------------------------------------------
        -- TEST 3: FULL AND OVERFLOW
        ------------------------------------------------
        report "TEST 3: FULL AND OVERFLOW";

        for i in 0 to 31 loop
            write_fifo(STD_LOGIC_VECTOR(TO_UNSIGNED(i, 32)));
        end loop;

        check(full = '1', "FIFO FULL ERROR");
        check(unsigned(level) = 32, "FULL LEVEL ERROR");

        write_fifo(x"AAAAAAAA");

        check(overflow = '1', "OVERFLOW ERROR");
        check(unsigned(level) = 32, "LEVEL CHANGED WHEN FULL");

        ------------------------------------------------
        -- TEST 4: EMPTY AND UNDERFLOW
        ------------------------------------------------
        report "TEST 4: EMPTY AND UNDERFLOW";

        for i in 0 to 31 loop
            read_fifo(STD_LOGIC_VECTOR(TO_UNSIGNED(i, 32)));
        end loop;

        check(empty = '1', "FIFO EMPTY ERROR");

        rd_en <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        rd_en <= '0';

        check(underflow = '1', "UNDERFLOW ERROR");
        check(unsigned(level) = 0, "LEVEL CHANGED WHEN EMPTY");

        ------------------------------------------------
        -- TEST 5: SIMULTANEOUS READ AND WRITE
        ------------------------------------------------
        report "TEST 5: SIMULTANEOUS READ AND WRITE";

        -- Reset to clear FIFO and error flags
        rst_n <= '0';
        wait for 20 ns;
        rst_n <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;

        write_fifo(x"AAAAAAAA");
        write_fifo(x"BBBBBBBB");

        wr_data <= x"CCCCCCCC";
        wr_en <= '1';
        rd_en <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        wr_en <= '0';
        rd_en <= '0';

        check(rd_data = x"AAAAAAAA", "SIMULTANEOUS READ DATA ERROR");
        check(unsigned(level) = 2, "SIMULTANEOUS LEVEL ERROR");

        read_fifo(x"BBBBBBBB");
        read_fifo(x"CCCCCCCC");

        ------------------------------------------------
        -- TEST 6: SIMULTANEOUS AT EMPTY AND FULL
        ------------------------------------------------
        report "TEST 6: SIMULTANEOUS AT EMPTY";

        rst_n <= '0';
        wait for 20 ns;
        rst_n <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;

        wr_data <= x"DDDDDDDD";
        wr_en <= '1';
        rd_en <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        wr_en <= '0';
        rd_en <= '0';

        check(unsigned(level) = 1, "EMPTY SIMULTANEOUS LEVEL ERROR");
        check(underflow = '1', "EMPTY SIMULTANEOUS UNDERFLOW ERROR");

        read_fifo(x"DDDDDDDD");

        report "TEST 6: SIMULTANEOUS AT FULL";

        rst_n <= '0';
        wait for 20 ns;
        rst_n <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;

        for i in 0 to 31 loop
            write_fifo(STD_LOGIC_VECTOR(TO_UNSIGNED(i, 32)));
        end loop;

        wr_data <= x"FFFFFFFF";
        wr_en <= '1';
        rd_en <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        wr_en <= '0';
        rd_en <= '0';

        check(rd_data = x"00000000", "FULL SIMULTANEOUS READ ERROR");
        check(full = '1', "FULL SIMULTANEOUS FULL ERROR");
        check(unsigned(level) = 32, "FULL SIMULTANEOUS LEVEL ERROR");
        check(overflow = '0', "FALSE OVERFLOW");

        ------------------------------------------------
        -- SUMMARY
        ------------------------------------------------
        report "TOTAL ERRORS: " & integer'image(errors);

        if errors = 0 then
            report "ALL TESTS PASSED!" severity note;
        else
            report "TESTS FAILED!" severity error;
        end if;

        wait;

    end process;

end sim;
