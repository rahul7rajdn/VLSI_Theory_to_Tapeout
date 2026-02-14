// `include "global_constants.svh"
// `include "cordic_constants.svh"

module scan_spi_agent (
   
     input logic                    nreset_i
    ,input logic                    clk_i
    
    // Scan Chain Interface
    ,input                          scan_in
    ,input                          update
    ,input                          capture
    ,input                          phi
    ,input                          phi_bar
    ,output                         scan_out

    ,output logic [3:0]             scan_clk_sel
    ,output logic [3:0]             scan_clk_out_sel
    ,output logic                   scan_clk_out_en
    
    //SPI Master interface
    ,input                          spi_master_mosi_i
    ,input                          spi_master_ss_i
    ,input                          spi_master_sck_i
    ,output logic                   spi_master_miso_o

    // Backup interface
    ,output logic [WORD_SIZE-1:0]   cpu_spi_master_addr_o
    ,output logic [WORD_SIZE-1:0]   cpu_spi_master_dat_o
    ,input logic [WORD_SIZE-1:0]    cpu_spi_master_dat_i
    ,output logic [3:0]             cpu_spi_master_sel_o
    ,input logic                    cpu_spi_master_ack_i
    ,output logic                   cpu_spi_master_cyc_o
    ,output logic                   cpu_spi_master_stb_o
    ,output logic                   cpu_spi_master_we_o

    // Scan Signals Control for RO
    ,output logic                   scan_ro0_en
    ,output logic [3:0]             scan_ro0_s
    ,output logic [1:0]             scan_ro0_fine
    ,output logic                   scan_ro1_en
    ,output logic [3:0]             scan_ro1_s
    ,output logic [1:0]             scan_ro1_fine
    
    // Scan control for synthesizable RO
    ,output logic                   scan_ro0_syn_en
    ,output logic [3:0]             scan_ro0_syn_fine
    ,output logic [2:0]             scan_ro0_syn_div
    ,output logic                   scan_ro1_syn_en
    ,output logic [3:0]             scan_ro1_syn_fine
    ,output logic [2:0]             scan_ro1_syn_div
    ,output logic [1:0]             scan_clk_sel_syn

    // Scan DLL Control
    ,output                         dll0_closed_loop_en_o
    ,output [59:0]                  dll0_open_loop_ctl_o
    ,output                         dll0_cpol_ctl_o
    ,input [59:0]                   dll0_scan_register_i
    ,input                          dll0_stable_i
    ,input                          dll0_lagging_i
    ,input                          dll0_leading_i
    ,output                         dll0_bypass_o
    ,input                          dll0_scan_cpol_i
    ,output                         dll0_scan_cpol_bypass_o    
    ,output                         lvl0_tile_en_o
    ,output                         dll0_sample_bypass_i
    ,output [4:0]                   dll0_sample_ctl_i

    // TILES MEMORIES
    ,output logic                   ext_ib_cenb_o
    ,output logic                   ext_ib_wenb_o
    ,output logic [8:0]             ext_ib_addr_o
    ,output logic [55:0]            ext_ib_data_o
    ,input  logic [55:0]            ext_ib_data_i

    ,output logic                   ext_wb_cenb_o
    ,output logic                   ext_wb_wenb_o
    ,output logic [8:0]             ext_wb_addr_o
    ,output logic [55:0]            ext_wb_data_o
    ,input  logic [55:0]            ext_wb_data_i

    ,output logic                   ext_ob_cenb_o
    ,output logic                   ext_ob_wenb_o
    ,output logic [8:0]             ext_ob_addr_o
    ,output logic [55:0]            ext_ob_data_o
    ,input  logic [55:0]            ext_ob_data_i

    ,output logic                   ext_ps_cenb_o
    ,output logic                   ext_ps_wenb_o
    ,output logic [8:0]             ext_ps_addr_o
    ,output logic [55:0]            ext_ps_data_o
    ,input  logic [55:0]            ext_ps_data_i

    ,output logic [256:0]           mem_ib_unused_i_o
    ,input  logic [133:0]           mem_ib_unused_o_i
    ,output logic [256:0]           mem_wb_unused_i_o
    ,input  logic [133:0]           mem_wb_unused_o_i
    ,output logic [256:0]           mem_ob_unused_i_o
    ,input  logic [133:0]           mem_ob_unused_o_i
    ,output logic [256:0]           mem_ps_unused_i_o
    ,input  logic [133:0]           mem_ps_unused_o_i

    // TILES SIGNALS
    ,output logic [3:0]             tiles_block_sel_o
    ,output                         tile_clk_en_o

    ,output logic                   tiles_start_o 
    ,output logic                   tiles_ext_en_o
    ,output logic [69:0]            tiles_test_config_o
    ,output logic [57:0]            tiles_data_config_o
    ,output logic [97:0]            tiles_ext_inputs_o
    ,input  logic [63:0]            tiles_ext_result_i
    ,input  logic                   tiles_ext_valid_i
    ,input  logic                   tiles_done_i
    ,output logic                   tile_to_mem_en_o
    ,output logic                   cpu_ctl_en_o


    // Scan Memory Interface
    ,output mem_4096_unused_in_t    mem_cpu_unused_i_o
    ,input  mem_4096_unused_out_t   mem_cpu_unused_o_i

    // mem - dll dummy
    ,input                          scan_mem_dummy_dll_i

);
    
    //Scan and SPI to Wishbone Logic
    logic scan_test_wb_sel;
    logic [31:0] scan_wb_dat_i;
    logic [31:0] scan_wb_addr;
    logic scan_wb_we;
    logic scan_wb_cyc;
    logic scan_wb_stb;
    logic [3:0] scan_wb_sel;
    logic [31:0] scan_wb_data_o;

    logic [31:0] spi_dat_i;
    logic [31:0] spi_addr;
    logic spi_we;
    logic spi_cyc;
    logic spi_stb;
    logic [3:0] spi_sel;
    logic [31:0] spi_dat_o;
    logic spi_ack;

    logic sm0_we;
    logic sm0_rde;
    logic scan_update_reg;
    logic scan_wb_request;
    
    assign scan_wb_sel = 4'hf;
    assign cpu_spi_master_cyc_o = ~scan_test_wb_sel ? spi_cyc : scan_wb_cyc;
    assign cpu_spi_master_stb_o = ~scan_test_wb_sel ? spi_stb : scan_wb_stb;
    assign cpu_spi_master_we_o = ~scan_test_wb_sel ? spi_we : scan_wb_we;
    assign cpu_spi_master_sel_o = ~scan_test_wb_sel ? spi_sel : scan_wb_sel;
    assign cpu_spi_master_addr_o = ~scan_test_wb_sel ? spi_addr : scan_wb_addr;
    assign cpu_spi_master_dat_o = ~scan_test_wb_sel ? spi_dat_o : scan_wb_data_o;
    assign scan_wb_dat_i = cpu_spi_master_dat_i;
    
    assign spi_ack = cpu_spi_master_ack_i;
    assign spi_dat_i = cpu_spi_master_dat_i;
    
    // Scan WB protocol
    assign scan_wb_request = update & ~scan_update_reg & (sm0_we | sm0_rde);
    assign scan_wb_we = sm0_we & scan_wb_stb;

    typedef enum logic [1:0] {
        S_IDLE,
        S_REQUEST,
        S_WAIT
    } state_e;

    state_e state, next_state;

    always_ff @(posedge clk_i or negedge nreset_i) begin
        if(!nreset_i) begin
            state <= S_IDLE;
            scan_update_reg <= '0;
        end
        else begin
            state <= next_state;
            scan_update_reg <= update;
        end
    end

    always_comb begin
        case(state)
            S_IDLE: begin
                if(scan_wb_request) next_state = S_REQUEST;
                else next_state = S_IDLE;
            end
            S_REQUEST: begin
                if(scan_wb_request)
                    next_state = S_REQUEST;
                else if(spi_ack)
                    next_state = S_IDLE;
                else
                    next_state = S_WAIT;
            end
            S_WAIT: begin
                if(spi_ack & ~scan_wb_request) next_state = S_IDLE;
                else if(scan_wb_request) next_state = S_REQUEST;
                else next_state = S_WAIT;
            end
            default: next_state = S_IDLE;
        endcase
    end

    logic n_wb_cyc, n_wb_stb;

    always_comb begin
        case(next_state)
            S_IDLE: begin
                n_wb_cyc = '0;
                n_wb_stb = '0;
            end
            S_REQUEST: begin
                n_wb_cyc = 1'b1;
                n_wb_stb = 1'b1;
            end
            S_WAIT: begin
                n_wb_cyc = 1'b1;
                n_wb_stb = '0;
            end
            default: begin
                n_wb_cyc = '0;
                n_wb_stb = '0;
            end
        endcase
    end

    always_ff @(posedge clk_i or negedge nreset_i) begin
        if(!nreset_i) begin
            scan_wb_cyc <= '0;
            scan_wb_stb <= '0;
        end else begin
            scan_wb_cyc <= n_wb_cyc;
            scan_wb_stb <= n_wb_stb;
        end
    end

    wb_spi_slave spi0 (
        .clk_i(clk_i),
        .nreset_i(nreset_i),

        .spi_mosi(spi_master_mosi_i),
        .spi_ss(spi_master_ss_i),
        .spi_sck(spi_master_sck_i),
        .spi_miso(spi_master_miso_o),

        .wb_ack_i(spi_ack),
        .wb_cyc_o(spi_cyc),
        .wb_stb_o(spi_stb),
        .wb_we_o(spi_we),
        .wb_sel_o(spi_sel),
        .wb_addr_o(spi_addr),
        .wb_dat_o(spi_dat_o),
        .wb_dat_i(spi_dat_i)
    );
    
    scan_module_test_scan sm0 (
        .scan_in                    (scan_in                        ),
        .scan_out                   (scan_out                       ),
        .update                     (update                         ),
        .capture                    (capture                        ),
        .phi                        (phi                            ),
        .phi_bar                    (phi_bar                        ),
        .scan_clk_sel               (scan_clk_sel                   ),
        .scan_clk_out_sel           (scan_clk_out_sel               ),
        .scan_clk_out_en            (scan_clk_out_en                ),
        .scan_ro0_en                (scan_ro0_en                    ),
        .scan_ro0_s                 (scan_ro0_s                     ),
        .scan_ro0_fine              (scan_ro0_fine                  ),
        .scan_ro1_en                (scan_ro1_en                    ),
        .scan_ro1_s                 (scan_ro1_s                     ),
        .scan_ro1_fine              (scan_ro1_fine                  ),
        .scan_ro0_syn_en            (scan_ro0_syn_en                ),
        .scan_ro0_syn_fine          (scan_ro0_syn_fine              ),
        .scan_ro0_syn_div           (scan_ro0_syn_div               ),
        .scan_ro1_syn_en            (scan_ro1_syn_en                ),
        .scan_ro1_syn_fine          (scan_ro1_syn_fine              ),
        .scan_ro1_syn_div           (scan_ro1_syn_div               ),
        .scan_clk_sel_syn           (scan_clk_sel_syn               ),
        .scan_test_wb_sel           (scan_test_wb_sel               ),
        .scan_wb_data_o             (scan_wb_data_o                 ),
        .scan_wb_addr_i             (scan_wb_addr                   ),
        .scan_wb_we                 (sm0_we                         ),
//      .scan_wb_rde(scan_wb_rde),
        .scan_wb_data_i             (scan_wb_dat_i                  ),
        .ext_ib_cenb_o              (ext_ib_cenb_o                  ),
        .ext_ib_wenb_o              (ext_ib_wenb_o                  ),
        .ext_ib_addr_o              (ext_ib_addr_o                  ),
        .ext_ib_data_o              (ext_ib_data_o                  ),
        .ext_ib_data_i              (ext_ib_data_i                  ),
        .ext_wb_cenb_o              (ext_wb_cenb_o                  ),
        .ext_wb_wenb_o              (ext_wb_wenb_o                  ),
        .ext_wb_addr_o              (ext_wb_addr_o                  ),
        .ext_wb_data_o              (ext_wb_data_o                  ),
        .ext_wb_data_i              (ext_wb_data_i                  ),
        .ext_ob_cenb_o              (ext_ob_cenb_o                  ),
        .ext_ob_wenb_o              (ext_ob_wenb_o                  ),
        .ext_ob_addr_o              (ext_ob_addr_o                  ),
        .ext_ob_data_o              (ext_ob_data_o                  ),
        .ext_ob_data_i              (ext_ob_data_i                  ),
        .ext_ps_cenb_o              (ext_ps_cenb_o                  ),
        .ext_ps_wenb_o              (ext_ps_wenb_o                  ),
        .ext_ps_addr_o              (ext_ps_addr_o                  ),
        .ext_ps_data_o              (ext_ps_data_o                  ),
        .ext_ps_data_i              (ext_ps_data_i                  ),
        .scan_tiles_block_sel       (tiles_block_sel_o              ),
        .scan_tiles_clk_en          (tile_clk_en_o                  ),   
        .tiles_start_i              (tiles_start_o                  ),
        .tiles_ext_en_i             (tiles_ext_en_o                 ),
        .tiles_test_config_i        (tiles_test_config_o            ),
        .tiles_data_config_i        (tiles_data_config_o            ),
        .tiles_ext_inputs_i         (tiles_ext_inputs_o             ),
        .tiles_ext_result_o         (tiles_ext_result_i             ),
        .tiles_ext_valid_o          (tiles_ext_valid_i              ),
        .tiles_done_o               (tiles_done_i                   ),
        .dll0_closed_loop_en        (dll0_closed_loop_en_o          ),
        .dll0_open_loop_ctl         (dll0_open_loop_ctl_o           ),
        .dll0_cpol_ctl              (dll0_cpol_ctl_o                ),
        .dll0_bypass                (dll0_bypass_o                  ),
        .dll0_sample_bypass_i       (dll0_sample_bypass_i           ),
        .dll0_sample_ctl_i          (dll0_sample_ctl_i              ),
        .dll0_scan_register         (dll0_scan_register_i           ),
        .dll0_stable                (dll0_stable_i                  ),
        .dll0_lagging               (dll0_lagging_i                 ),
        .dll0_leading               (dll0_leading_i                 ),
        .dll0_scan_cpol             (dll0_scan_cpol_i               ),
        .dll0_scan_cpol_bypass      (dll0_scan_cpol_bypass_o        ),
        .tile_to_mem_en             (tile_to_mem_en_o               ),
        .cpu_ctl_en                 (cpu_ctl_en_o                   ),
        .mem_cpu_unused_i_WENA      (mem_cpu_unused_i_o.WENA        ),
        .mem_cpu_unused_i_DA        (mem_cpu_unused_i_o.DA          ),
        .mem_cpu_unused_i_EMAA      (mem_cpu_unused_i_o.EMAA        ),
        .mem_cpu_unused_i_EMAB      (mem_cpu_unused_i_o.EMAB        ),
        .mem_cpu_unused_i_TENA      (mem_cpu_unused_i_o.TENA        ),
        .mem_cpu_unused_i_BENA      (mem_cpu_unused_i_o.BENA        ),
        .mem_cpu_unused_i_TCENA     (mem_cpu_unused_i_o.TCENA       ),
        .mem_cpu_unused_i_TWENA     (mem_cpu_unused_i_o.TWENA       ),
        .mem_cpu_unused_i_TAA       (mem_cpu_unused_i_o.TAA         ),
        .mem_cpu_unused_i_TDA       (mem_cpu_unused_i_o.TDA         ),
        .mem_cpu_unused_i_TQA       (mem_cpu_unused_i_o.TQA         ),
        .mem_cpu_unused_i_TENB      (mem_cpu_unused_i_o.TENB        ),
        .mem_cpu_unused_i_BENB      (mem_cpu_unused_i_o.BENB        ),
        .mem_cpu_unused_i_TCENB     (mem_cpu_unused_i_o.TCENB       ),
        .mem_cpu_unused_i_TWENB     (mem_cpu_unused_i_o.TWENB       ),
        .mem_cpu_unused_i_TAB       (mem_cpu_unused_i_o.TAB         ),
        .mem_cpu_unused_i_TDB       (mem_cpu_unused_i_o.TDB         ),
        .mem_cpu_unused_i_TQB       (mem_cpu_unused_i_o.TQB         ),
        .mem_cpu_unused_i_GWENA     (mem_cpu_unused_i_o.GWENA       ),
        .mem_cpu_unused_i_TGWENA    (mem_cpu_unused_i_o.TGWENA      ),
        .mem_cpu_unused_i_TGWENB    (mem_cpu_unused_i_o.TGWENB      ),
        .mem_cpu_unused_i_RETN      (mem_cpu_unused_i_o.RETN        ),
        .mem_cpu_unused_o_CENYA     (mem_cpu_unused_o_i.CENYA       ),
        .mem_cpu_unused_o_WENYA     (mem_cpu_unused_o_i.WENYA       ),
        .mem_cpu_unused_o_AYA       (mem_cpu_unused_o_i.AYA         ),
        .mem_cpu_unused_o_DYA       (mem_cpu_unused_o_i.DYA         ),
        .mem_cpu_unused_o_CENYB     (mem_cpu_unused_o_i.CENYB       ),
        .mem_cpu_unused_o_WENYB     (mem_cpu_unused_o_i.WENYB       ),
        .mem_cpu_unused_o_AYB       (mem_cpu_unused_o_i.AYB         ),
        .mem_cpu_unused_o_DYB       (mem_cpu_unused_o_i.DYB         ),
        .mem_cpu_unused_o_GWENYA    (mem_cpu_unused_o_i.GWENYA      ),
        .mem_cpu_unused_o_GWENYB    (mem_cpu_unused_o_i.GWENYB      ),
        .mem_ib_unused_i_o          (mem_ib_unused_i_o              ),
        .mem_ib_unused_o_i          (mem_ib_unused_o_i              ),
        .mem_wb_unused_i_o          (mem_wb_unused_i_o              ),
        .mem_wb_unused_o_i          (mem_wb_unused_o_i              ),
        .mem_ob_unused_i_o          (mem_ob_unused_i_o              ),
        .mem_ob_unused_o_i          (mem_ob_unused_o_i              ),
        .mem_ps_unused_i_o          (mem_ps_unused_i_o              ),
        .mem_ps_unused_o_i          (mem_ps_unused_o_i              ),
        .mem_dummy_dll              (scan_mem_dummy_dll_i           )
    );

endmodule

