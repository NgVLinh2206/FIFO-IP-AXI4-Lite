`timescale 1ns / 1ps

import axi_vip_pkg::*;
import design_1_axi_vip_0_0_pkg::*;

module tb_fifo_axi_vip;

    bit aclk = 0;
    bit aresetn = 0;
    wire irq;

    always #5 aclk = ~aclk;

    design_1_wrapper dut (
        .aclk_0    (aclk),
        .aresetn_0 (aresetn),
        .irq_0     (irq)
    );

    design_1_axi_vip_0_0_mst_t mst_agent;

    xil_axi_prot_t prot = 0;
    xil_axi_resp_t resp;

    bit [31:0] read_data;

    localparam FIFO_DATA      = 32'h00;
    localparam FIFO_STATUS    = 32'h04;
    localparam FIFO_LEVEL     = 32'h08;
    localparam FIFO_THRESHOLD = 32'h0C;
    localparam IRQ_ENABLE     = 32'h10;
    localparam IRQ_STATUS     = 32'h14;
    localparam FIFO_CTRL      = 32'h18;

    localparam FIFO_BASE = 32'h44A00000;

    integer pass_count = 0;
    integer fail_count = 0;

    task automatic axi_write(
        input bit [31:0] addr,
        input bit [31:0] data
    );
    begin
        mst_agent.AXI4LITE_WRITE_BURST(
            FIFO_BASE + addr,
            prot,
            data,
            resp
        );

        if (resp != 0) begin
            $display("AXI WRITE ERROR: ADDR=%h RESP=%h",
                     addr, resp);
            fail_count = fail_count + 1;
        end
    end
    endtask

    task automatic axi_read(
        input bit [31:0] addr,
        output bit [31:0] data
    );
    begin
        mst_agent.AXI4LITE_READ_BURST(
            FIFO_BASE + addr,
            prot,
            data,
            resp
        );

        if (resp != 0) begin
            $display("AXI READ ERROR: ADDR=%h RESP=%h",
                     addr, resp);
            fail_count = fail_count + 1;
        end
    end
    endtask

    task automatic check_value(
        input string test_name,
        input bit condition
    );
    begin
        if (condition) begin
            $display("[PASS] %s", test_name);
            pass_count = pass_count + 1;
        end
        else begin
            $display("[FAIL] %s", test_name);
            fail_count = fail_count + 1;
        end
    end
    endtask

    task automatic fifo_reset;
    begin
        axi_write(FIFO_CTRL, 32'h00000001);
        repeat (5) @(posedge aclk);
    end
    endtask

    integer i;

    initial begin

        $display("");
        $display("======================================");
        $display("       FIFO AXI VIP TEST START");
        $display("======================================");

        mst_agent = new(
            "AXI VIP Master",
            dut.design_1_i.axi_vip_0.inst.IF
        );

        mst_agent.start_master();

        aresetn = 0;
        repeat (10) @(posedge aclk);
        aresetn = 1;
        repeat (10) @(posedge aclk);

        $display("\n--- TEST 1: RESET / EMPTY ---");

        axi_read(FIFO_STATUS, read_data);
        check_value("FIFO EMPTY",
                    read_data[1] == 1'b1);

        axi_read(FIFO_LEVEL, read_data);
        check_value("FIFO LEVEL = 0",
                    read_data == 0);

        $display("\n--- TEST 2: FIFO WRITE / READ ---");

        axi_write(FIFO_DATA, 32'h12345678);
        axi_write(FIFO_DATA, 32'hAABBCCDD);
        axi_write(FIFO_DATA, 32'h55667788);

        axi_read(FIFO_LEVEL, read_data);
        check_value("LEVEL = 3",
                    read_data == 3);

        axi_read(FIFO_DATA, read_data);
        check_value("READ DATA 1",
                    read_data == 32'h12345678);

        axi_read(FIFO_DATA, read_data);
        check_value("READ DATA 2",
                    read_data == 32'hAABBCCDD);

        axi_read(FIFO_DATA, read_data);
        check_value("READ DATA 3",
                    read_data == 32'h55667788);

        axi_read(FIFO_LEVEL, read_data);
        check_value("FIFO EMPTY AFTER READ",
                    read_data == 0);

        $display("\n--- TEST 3: FIFO FULL ---");

        fifo_reset();

        for (i = 0; i < 32; i = i + 1)
            axi_write(FIFO_DATA, i + 1);

        axi_read(FIFO_STATUS, read_data);
        check_value("FIFO FULL FLAG",
                    read_data[0] == 1'b1);

        axi_read(FIFO_LEVEL, read_data);
        check_value("FIFO LEVEL = 32",
                    read_data == 32);

        $display("\n--- TEST 4: FIFO OVERFLOW ---");

        axi_write(FIFO_DATA, 32'hFFFFFFFF);

        axi_read(FIFO_STATUS, read_data);
        check_value("OVERFLOW FLAG",
                    read_data[2] == 1'b1);

        $display("\n--- TEST 5: FIFO UNDERFLOW ---");

        fifo_reset();

        axi_read(FIFO_DATA, read_data);

        axi_read(FIFO_STATUS, read_data);
        check_value("UNDERFLOW FLAG",
                    read_data[3] == 1'b1);

        $display("\n--- TEST 6: THRESHOLD REGISTER ---");

        fifo_reset();

        axi_write(FIFO_THRESHOLD, 32'd4);
        axi_read(FIFO_THRESHOLD, read_data);

        check_value("THRESHOLD = 4",
                    read_data == 4);

        $display("\n--- TEST 7: FIFO INTERRUPT ---");

        axi_write(IRQ_STATUS, 32'h00000001);
        axi_write(IRQ_ENABLE, 32'h00000001);

        axi_write(FIFO_DATA, 32'h11111111);
        axi_write(FIFO_DATA, 32'h22222222);
        axi_write(FIFO_DATA, 32'h33333333);
        axi_write(FIFO_DATA, 32'h44444444);

        repeat (5) @(posedge aclk);

        axi_read(IRQ_STATUS, read_data);
        check_value("IRQ STATUS SET",
                    read_data[0] == 1'b1);

        check_value("IRQ OUTPUT HIGH",
                    irq == 1'b1);

        // Xoa co ngat W1C
        axi_write(IRQ_STATUS, 32'h00000001);

        repeat (5) @(posedge aclk);

        axi_read(IRQ_STATUS, read_data);
        check_value("IRQ STATUS CLEARED",
                    read_data[0] == 1'b0);

        check_value("IRQ OUTPUT LOW",
                    irq == 1'b0);

        $display("\n--- TEST 8: FIFO SOFTWARE RESET ---");

        fifo_reset();

        axi_read(FIFO_LEVEL, read_data);
        check_value("LEVEL AFTER RESET = 0",
                    read_data == 0);

        axi_read(FIFO_STATUS, read_data);
        check_value("EMPTY AFTER RESET",
                    read_data[1] == 1'b1);

        $display("");
        $display("======================================");
        $display("       FIFO AXI VIP TEST SUMMARY");
        $display("======================================");

        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TEST FAILED!");

        $display("======================================");

        #100;
        $finish;
    end

endmodule
