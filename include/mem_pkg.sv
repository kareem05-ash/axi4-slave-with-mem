package mem_pkg;
    localparam int unsigned DATA_WIDTH = 32;
    localparam int unsigned ADDR_WIDTH = 10;   // 1024 location
    localparam int unsigned DEPTH = 2**ADDR_WIDTH;

    typedef struct packed {
        logic rst_n, mem_en, mem_we;
        logic [ADDR_WIDTH-1 : 0] mem_addr;
        logic [DATA_WIDTH-1 : 0] mem_wdata;
    } mem_tr_t;

    class MemTransaction;
        rand mem_tr_t mem_tr;

        // assert rst_n with low propability
        constraint rst_n_c {mem_tr.rst_n dist {1'b0 := 5, 1'b1 := 95};}
        // assert mem_en with high propability
        constraint mem_en_c {mem_tr.mem_en dist {1'b0 := 5, 1'b1 := 95};}

    endclass : MemTransaction

    class Scoreboard;
        static logic [DATA_WIDTH-1 : 0] mem [logic [ADDR_WIDTH-1 : 0]];
        static int unsigned failed_lines [$];
        static int unsigned tot_tests = 0;
        static int unsigned passed    = 0;
        static logic [DATA_WIDTH-1 : 0] mem_rdata_gm = '0;

        static function void init();
            for (int i = 0; i < DEPTH; i++) begin
                mem [i] = '0;
            end
        endfunction : init

        function automatic void gm(const ref MemTransaction tr);
            if (!tr.mem_tr.rst_n)
                mem_rdata_gm = '0;
            else if (tr.mem_tr.mem_en && !tr.mem_tr.mem_we) 
                mem_rdata_gm = mem [tr.mem_tr.mem_addr];        // read
            else if (tr.mem_tr.mem_en && tr.mem_tr.mem_we)
                mem [tr.mem_tr.mem_addr] = tr.mem_tr.mem_wdata; // write
        endfunction : gm

        function automatic void check(
                MemTransaction mem_tr,
                logic [DATA_WIDTH-1 : 0] mem_rdata_dut
            );
            tot_tests++;
            if (mem_rdata_dut === mem_rdata_gm) begin
                passed++;
                $display("%04d) [PASS] rst_n: %b, mem_en: %b, mem_we: %b, mem_addr: 0x%3h, mem_wdata: %4h_%4h | mem_rdata_dut: %4h_%4h, mem_rdata_gm: %4h_%4h",
                            tot_tests,
                            mem_tr.mem_tr.rst_n,
                            mem_tr.mem_tr.mem_en,
                            mem_tr.mem_tr.mem_we,
                            mem_tr.mem_tr.mem_addr,
                            mem_tr.mem_tr.mem_wdata[DATA_WIDTH-1 : (DATA_WIDTH/2)],
                            mem_tr.mem_tr.mem_wdata[(DATA_WIDTH/2)-1 : 0],
                            mem_rdata_dut[DATA_WIDTH-1 : DATA_WIDTH/2],
                            mem_rdata_dut[DATA_WIDTH/2-1 : 0],
                            mem_rdata_gm[DATA_WIDTH-1 : DATA_WIDTH/2],
                            mem_rdata_gm[DATA_WIDTH/2-1 : 0]);
            end else begin
                failed_lines.push_back(tot_tests);
                $display("%04d) xx[FAIL] rst_n: %b, mem_en: %b, mem_we: %b, mem_addr: 0x%3h, mem_wdata: %4h_%4h | mem_rdata_dut: %4h_%4h, mem_rdata_gm: %4h_%4h",
                            tot_tests,
                            mem_tr.mem_tr.rst_n,
                            mem_tr.mem_tr.mem_en,
                            mem_tr.mem_tr.mem_we,
                            mem_tr.mem_tr.mem_addr,
                            mem_tr.mem_tr.mem_wdata[DATA_WIDTH-1 : (DATA_WIDTH/2)],
                            mem_tr.mem_tr.mem_wdata[(DATA_WIDTH/2)-1 : 0],
                            mem_rdata_dut[DATA_WIDTH-1 : DATA_WIDTH/2],
                            mem_rdata_dut[DATA_WIDTH/2-1 : 0],
                            mem_rdata_gm[DATA_WIDTH-1 : DATA_WIDTH/2],
                            mem_rdata_gm[DATA_WIDTH/2-1 : 0]);
            end
        endfunction : check

        static function void summary();
            $display("\n---------------------------------------------");
            $display("--------------- End Simulation --------------");
            $display("---------------------------------------------");
            $display(" > Total Tests    : %0d", tot_tests);
            $display(" > Passed Tests   : %0d", passed);
            $display(" > Failed Tests   : %0d", tot_tests - passed);
            $display(" > Pass Rate      : %0.2f%%", 100 * (real'(passed) / real'(tot_tests)));
            $display(" > Failed Lines   : %p\n", failed_lines);
            $stop;
        endfunction : summary
    endclass : Scoreboard
endpackage : mem_pkg
