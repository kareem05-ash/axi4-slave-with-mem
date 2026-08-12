import mem_pkg::*;
module axi_mem_tb;
    MemTransaction tr;
    Scoreboard scb;
    // DUT Signals
        logic clk;
        mem_tr_t mem_tr;
        logic [DATA_WIDTH-1 : 0] mem_rdata;
    // DUT Instantiation
        axi4_memory #(
            .DATA_WIDTH(DATA_WIDTH /* default 32 */),
            .ADDR_WIDTH(ADDR_WIDTH /* default 10 */),
            .DEPTH     (DEPTH /* default 1024 */)
        ) dut (
            .clk      (clk),
            .rst_n    (mem_tr.rst_n),
            .mem_en   (mem_tr.mem_en),
            .mem_we   (mem_tr.mem_we),
            .mem_addr (mem_tr.mem_addr),
            .mem_wdata(mem_tr.mem_wdata),
            .mem_rdata(mem_rdata)
        );
    // CLK Generation
        initial clk = '0;
        always #5ns clk = ~clk;
    // Tasks & Functions
        task reset();
            @(negedge clk);
            mem_tr.rst_n = 0;       // assert rst_n
            mem_tr.mem_en = 0;      // default value
            mem_tr.mem_we = 0;      // default value
            mem_tr.mem_addr = '0;   // deafult value
            mem_tr.mem_wdata = '0;  // default value
            @(negedge clk);
            mem_tr.rst_n = 1;       // release rst_n
        endtask : reset

        task gen_drive_check();
            tr = new();
            scb = new();
            assert (tr.randomize()) else $finish;
            @(negedge clk);
            mem_tr = tr.mem_tr;     // drive dut
            scb.gm(tr);    // drive gm
            @(negedge clk);
            scb.check(tr, mem_rdata);
        endtask : gen_drive_check

    // Apply Test Cases
        initial begin
            reset();
            Scoreboard::init();
            repeat (1000)    gen_drive_check();
            #10ns;
            scb.summary();
        end
endmodule
