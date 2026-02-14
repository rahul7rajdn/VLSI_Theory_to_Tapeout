
// Slightly modified from hive_soc
module fpga_top (
    input nreset_i_async
    ,input riscv_en_i_async

    ,input pad0_clk_i
    ,input pad1_clk_i
    ,output test_clk_o
    ,output test_clk_en_o

    //Backup interface
    ,input spi_master_mosi_i
    ,input spi_master_ss_i
    ,input spi_master_sck_i
    ,output spi_master_miso_o

    //Scan chain
    ,input 	 scan_in
    ,input 	 update
    ,input 	 capture
    ,input 	 phi
    ,input 	 phi_bar
    ,output scan_out

    ,output riscv_gpio0_o
    ,output riscv_gpio1_o
    ,input riscv_gpio0_i
    ,input riscv_gpio1_i
    // UART
    ,input uart0_rxd
    ,output uart0_txd
    // additional signals for FPGA debug
	,input  logic       ro0_clk_i
    ,input  logic       ro1_clk_i
    ,output logic       nreset_i_async_o
    ,output logic       tiles_clk_en_o
	,output logic       tiles_clk_o
	,output logic       cpu_clk_o
	,output logic       tiles_ext_valid_o
	,output logic       tiles_done_o
	,output logic [6:0] digit5_o
	,output logic [6:0] digit4_o
	,output logic [6:0] digit3_o
	,output logic [6:0] digit2_o
	,output logic [6:0] digit1_o
	,output logic [6:0] digit0_o
    // hot fix error infering RAM
    ,output logic [31:0] ob_mem_data_o_w
);

localparam TILES_NUM = 15;

//------------------ Signal Definitions ------------------//

    // Clock & reset signals.
    wire tile_clk;
    wire tile_clk_hive;
    wire tile_clk_sample_hive;
    wire cpu_clk;
    wire reset_i_async;

    // Custom RO signals.
    wire ro0_clk;
    wire ro0_en;
    wire [3:0] ro0_s;
    wire [1:0] ro0_fine;
    wire ro1_clk;
    wire ro1_en;
    wire [3:0] ro1_s;
    wire [1:0] ro1_fine;

    // Synthesized RO signals.
    wire       ro0_syn_en;
    wire [3:0] ro0_syn_fine;
    wire [2:0] ro0_syn_div;
    wire       ro0_syn_clk;
    wire       ro1_syn_en;
    wire [3:0] ro1_syn_fine;
    wire [2:0] ro1_syn_div;
    wire       ro1_syn_clk;

    // Miscallaneous clocking.
    wire [3:0] scan_clk_sel;
    wire [1:0] scan_clk_sel_syn;
    wire [3:0] scan_clk_out_sel;

    //One-hot busses; one bit per cordic module
    wire                 tiles_clk_en;
    wire [TILES_NUM-1:0] dll_tiles_clk_en_low;
    wire [TILES_NUM-1:0] dll_tiles_clk_en_hive;
    wire [TILES_NUM-1:0] tiles_sample_clk;
    wire [TILES_NUM-1:0] tiles_sample_clk_hive;
    wire                 tile_to_mem_en;

    // tile memories
    logic           ext_ib_cenb_i_w;
    logic           ext_ib_wenb_i_w;
    logic [8:0]     ext_ib_addr_i_w;
    logic [55:0]    ext_ib_data_i_w;
    logic [55:0]    ext_ib_data_o_w;

    logic           ext_wb_cenb_i_w;
    logic           ext_wb_wenb_i_w;
    logic [8:0]     ext_wb_addr_i_w;
    logic [55:0]    ext_wb_data_i_w;
    logic [55:0]    ext_wb_data_o_w;

    logic           ext_ob_cenb_i_w;
    logic           ext_ob_wenb_i_w;
    logic [8:0]     ext_ob_addr_i_w;
    logic [55:0]    ext_ob_data_i_w;
    logic [55:0]    ext_ob_data_o_w;

    logic           ext_ps_cenb_i_w;
    logic           ext_ps_wenb_i_w;
    logic [8:0]     ext_ps_addr_i_w;
    logic [55:0]    ext_ps_data_i_w;
    logic [55:0]    ext_ps_data_o_w;

    logic [256:0]   mem_ib_unused_i_w;
    logic [133:0]   mem_ib_unused_o_w;
    logic [256:0]   mem_wb_unused_i_w;
    logic [133:0]   mem_wb_unused_o_w;
    logic [256:0]   mem_ob_unused_i_w;
    logic [133:0]   mem_ob_unused_o_w;
    logic [256:0]   mem_ps_unused_i_w;
    logic [133:0]   mem_ps_unused_o_w;

    // tile control
    logic [3:0]     tiles_block_sel_w;

    // tile inputs
    logic        scan_tiles_start;
    logic        tiles_start;
    logic        tiles_start_sync;      // sync start
    logic        tiles_ext_en;
    logic [69:0] tiles_test_config;
    logic [57:0] tiles_data_config;
    logic [97:0] tiles_ext_inputs;

    // tile outputs
    logic           ob_mem_cenb_o_low;
    logic           ob_mem_wenb_o_low;
    logic [8:0]     ob_mem_addr_o_low;
    logic [31:0]    ob_mem_data_o_low;
    logic           ps_mem_cenb_o_low;
    logic           ps_mem_wenb_o_low;
    logic [8:0]     ps_mem_addr_o_low;
    logic [31:0]    ps_mem_data_o_low;
    logic           wb_mem_cenb_o_low;
    logic           wb_mem_wenb_o_low;
    logic [8:0]     wb_mem_addr_o_low;
    logic           ib_mem_cenb_o_low;
    logic           ib_mem_wenb_o_low;
    logic [8:0]     ib_mem_addr_o_low;
    logic [63:0]    ext_result_o_low ;
    logic           ext_valid_o_low  ;
    logic           sample_clk_o_low ;
    logic           done_o_low       ;

    logic           ob_mem_cenb_hive ;
    logic           ob_mem_wenb_hive ;
    logic [8:0]     ob_mem_addr_hive ;
    logic [31:0]    ob_mem_data_hive ;
    logic           ps_mem_cenb_hive ;
    logic           ps_mem_wenb_hive ;
    logic [8:0]     ps_mem_addr_hive ;
    logic [31:0]    ps_mem_data_hive ;
    logic           wb_mem_cenb_hive ;
    logic           wb_mem_wenb_hive ;
    logic [8:0]     wb_mem_addr_hive ;
    logic           ib_mem_cenb_hive ;
    logic           ib_mem_wenb_hive ;
    logic [8:0]     ib_mem_addr_hive ;
    logic [63:0]    ext_result_hive  ;
    logic           ext_valid_hive   ;
    logic           sample_clk_hive  ;
    logic           done_hive        ;
    logic           lvl_en           ;

    logic           ob_mem_cenb_stable ;
    logic           ps_mem_cenb_stable ;
    logic           wb_mem_cenb_stable ;
    logic           ib_mem_cenb_stable ;

    logic [31:0]    ib_mem_data_o_w;
    logic [31:0]    wb_mem_data_o_w;
    // logic [31:0]    ob_mem_data_o_w;
    logic [31:0]    ps_mem_data_o_w;

    logic [23:0]    ib_mem_data_ignored;
    logic [23:0]    wb_mem_data_ignored;
    logic [23:0]    ob_mem_data_ignored;
    logic [23:0]    ps_mem_data_ignored;

    // DLL IO
    wire dll0_closed_loop_en;
    wire [59:0] dll0_open_loop_ctl;
    wire dll0_cpol_ctl;
    wire [59:0] dll0_scan_register;
    wire dll0_stable;
    wire dll0_lagging;
    wire dll0_leading;
    wire dll0_bypass;
    wire dll0_scan_cpol;
    wire dll0_scan_cpol_bypass;
    wire        dll0_sample_bypass;
    wire [4:0]  dll0_sample_ctl;

    // Hive block
    logic [31:0]            cpu_spi_master_addr;
    logic [31:0]            cpu_spi_master_dat_o;
    logic [31:0]            cpu_spi_master_dat_i;
    logic [3:0]             cpu_spi_master_sel;
    logic                   cpu_spi_master_ack;
    logic                   cpu_spi_master_cyc;
    logic                   cpu_spi_master_stb;
    logic                   cpu_spi_master_we;

    logic [295:0]           mem_cpu_unused_i;
    logic [155:0]           mem_cpu_unused_o;

    // DLL
    logic                   mem_dummy_dll_r;
    logic                   tile_clk_array;
    logic                   clk_sample;

    // Hive block - scan mux
    logic                       scan_cpu_ctl_en;
    logic                       cpu_start;

    // SA Memory
    logic [31:0]                cpu_sa_mem_rd_data_i_w;
    logic                       cpu_sa_mem_rd_en_o_w;
    logic [2:0]                 cpu_sa_mem_wr_en_o_w;
    logic [31:0]                cpu_sa_mem_wr_data_o_w;
    logic [8:0]                 cpu_sa_mem_addr_o_w;

    // SA Interface
    logic                       cpu_sa_start_o_w;
    logic [57:0]                cpu_sa_conf_o_w;
    logic [3:0]                 cpu_sa_select_o_w;
    logic                       cpu_sa_cdc_update_o_w;
    logic                       sa_cdc_update_done_i_w;
    logic                       cpu_sa_cdc_update_sync_r;


    logic [57:0]                cpu_sa_conf_o_r;
    logic [3:0]                 cpu_sa_select_o_r;

    //
    logic                       mux_ext_ib_cenb_i_w;
    logic                       mux_ext_ib_wenb_i_w;
    logic [8:0]                 mux_ext_ib_addr_i_w;
    logic [55:0]                mux_ext_ib_data_i_w;

    logic                       mux_ext_wb_cenb_i_w;
    logic                       mux_ext_wb_wenb_i_w;
    logic [8:0]                 mux_ext_wb_addr_i_w;
    logic [55:0]                mux_ext_wb_data_i_w;

    logic                       mux_ext_ob_cenb_i_w;
    logic                       mux_ext_ob_wenb_i_w;
    logic [8:0]                 mux_ext_ob_addr_i_w;
    logic [55:0]                mux_ext_ob_data_i_w;

    logic                       mux_ext_ps_cenb_i_w;
    logic                       mux_ext_ps_wenb_i_w;
    logic [8:0]                 mux_ext_ps_addr_i_w;
    logic [55:0]                mux_ext_ps_data_i_w;


    logic [57:0]                scan_tiles_data_config;
    logic [3:0]                 scan_tiles_block_sel_w;

//------------------- FPGA -------------------//

	// assign ro0_clk_out              = tile_clk;
	// assign ro1_clk_out              = cpu_clk;

	assign nreset_i_async_o			= reset_i_async;
	assign tiles_clk_en_o		    = tiles_clk_en;
	assign tiles_done_o	            = done_o_low;
	assign tiles_clk_o		        = tile_clk_array;
	assign cpu_clk_o                = cpu_clk;
    assign tiles_ext_valid_o        = ext_valid_o_low;


	drive_6dig_7segs tile0_7seg	(
	.disp_value( ext_result_o_low[23:0] )    // value to display on digits

	,.digit5(digit5_o)        // segments to light on left-most digit
	,.digit4(digit4_o)        //   ...
	,.digit3(digit3_o)        //   ...
	,.digit2(digit2_o)        //   ...
	,.digit1(digit1_o)        //   ...
	,.digit0(digit0_o)        // segments to light on right-most digit
	);

//------------------- Clock Management -------------------//

    clock_mux clkmod0 (
		.ro0_clk_i(ro0_clk_i)
        ,.nreset_i_async(nreset_i_async)
		,.ro1_clk_i(ro1_clk_i)
        ,.pad0_clk_i(pad0_clk_i)
        ,.pad1_clk_i(pad1_clk_i)
        ,.scan_clk_sel(scan_clk_sel)
        ,.scan_clk_out_sel(scan_clk_out_sel)
        ,.cpu_clk_o(cpu_clk)
        ,.tile_clk_o(tile_clk)
        ,.reset_i_async(reset_i_async)
        ,.scan_pad_clk_test_o(test_clk_o)
        ,.scan_pad_clk_test_en_i(test_clk_en_o)
    );

//------------------- Ring Oscillators -------------------//
// Notice that ROs are macros that cannot be synthesized on an FPGA
// Instead we will rely on the internal clocks provided by the FPGA SoC
// Look at the pin assignments for ro0_clk_i, ro1_clk_i, pad0_clk_i, pad1_clk_i

    // ro_ip_with_converter_gp ro0 (
    //      .enable     (ro0_en)
    //     ,.fine       (ro0_fine)
    //     ,.s          (ro0_s)
    //     ,.clk_sel    (scan_clk_sel_syn[0])
    //     ,.clk_ext_in (ro0_syn_clk)
    //     ,.clk_out    (ro0_clk)
    //     ,.clk_out_pre_lvl()
    //     ,.c()
    // );

    // ring_osc ro0_syn (
    //      .en_i     (ro0_syn_en)
    //     ,.fine_i   (ro0_syn_fine)
    //     ,.coarse_i (ro0_syn_div)
    //     ,.clk_o    (ro0_syn_clk)
    // );

    // ro_ip_with_converter_gp ro1 (
    //      .enable     (ro1_en)
    //     ,.fine       (ro1_fine)
    //     ,.s          (ro1_s)
    //     ,.clk_sel    (scan_clk_sel_syn[1])
    //     ,.clk_ext_in (ro1_syn_clk)
    //     ,.clk_out    (ro1_clk)
    //     ,.clk_out_pre_lvl()
    //     ,.c()
    // );

    // ring_osc ro1_syn (
    //      .en_i     (ro1_syn_en)
    //     ,.fine_i   (ro1_syn_fine)
    //     ,.coarse_i (ro1_syn_div)
    //     ,.clk_o    (ro1_syn_clk)
    // );

//---------------------- Hive Block ----------------------//

    // hive_block hive0 (
    //      .cpu_clk_i             (cpu_clk                )
    //     ,.nreset_i_async        (nreset_i_async         )
    //     ,.riscv_en_i_async      (riscv_en_i_async       )

    //     ,.riscv_gpio0_o         (riscv_gpio0_o          )
    //     ,.riscv_gpio1_o         (riscv_gpio1_o          )
    //     ,.riscv_gpio0_i         (riscv_gpio0_i          )
    //     ,.riscv_gpio1_i         (riscv_gpio1_i          )

    //     ,.uart0_rxd             (uart0_rxd              )
    //     ,.uart0_txd             (uart0_txd              )

    //     ,.cpu_spi_master_addr   (cpu_spi_master_addr    )
    //     ,.cpu_spi_master_dat_o  (cpu_spi_master_dat_o   )
    //     ,.cpu_spi_master_dat_i  (cpu_spi_master_dat_i   )
    //     ,.cpu_spi_master_sel    (cpu_spi_master_sel     )
    //     ,.cpu_spi_master_ack    (cpu_spi_master_ack     )
    //     ,.cpu_spi_master_cyc    (cpu_spi_master_cyc     )
    //     ,.cpu_spi_master_stb    (cpu_spi_master_stb     )
    //     ,.cpu_spi_master_we     (cpu_spi_master_we      )

    //     ,.mem_cpu_unused_i      (mem_cpu_unused_i       )
    //     ,.mem_cpu_unused_o      (mem_cpu_unused_o       )

    //     ,.cpu_sa_mem_rd_data_i  (cpu_sa_mem_rd_data_i_w )
    //     ,.cpu_sa_mem_rd_en_o    (cpu_sa_mem_rd_en_o_w   )
    //     ,.cpu_sa_mem_wr_en_o    (cpu_sa_mem_wr_en_o_w   )
    //     ,.cpu_sa_mem_wr_data_o  (cpu_sa_mem_wr_data_o_w )
    //     ,.cpu_sa_mem_addr_o     (cpu_sa_mem_addr_o_w    )

    //     ,.sa_done_i             (done_hive              )
    //     ,.cpu_sa_start_o        (cpu_sa_start_o_w       )
    //     ,.cpu_sa_conf_o         (cpu_sa_conf_o_w        )
    //     ,.cpu_sa_select_o       (cpu_sa_select_o_w      )
    //     ,.cpu_sa_cdc_update_o   (cpu_sa_cdc_update_o_w  )
    //     ,.sa_cdc_update_done_i  (sa_cdc_update_done_i_w )

    // );

    // logic nreset_tile;
    // logic r_sync_tile;

    // always_ff @(posedge tile_clk or negedge nreset_i_async) begin
    //     if (!nreset_i_async) begin
    //         {nreset_tile, r_sync_tile} <= 2'b00;
    //     end else begin
    //         {nreset_tile, r_sync_tile} <= {r_sync_tile,1'b1};
    //     end
    // end

    // // sync signals from cpu to tile array
    // always_ff @(posedge tile_clk) begin
    //     if(!nreset_tile) begin
    //             cpu_sa_conf_o_r     <= '0;
    //             cpu_sa_select_o_r   <= '0;
    //     end else begin
    //         if(cpu_sa_cdc_update_sync_r) begin
    //             cpu_sa_conf_o_r     <= cpu_sa_conf_o_w;
    //             cpu_sa_select_o_r   <= cpu_sa_select_o_w;
    //         end
    //     end
    // end

    // cdc_ack_logic cdcack0 (
    //      .clk_i           (tile_clk                 )
    //     ,.nreset_i        (nreset_tile              )
    //     ,.async_update_i  (cpu_sa_cdc_update_o_w    )
    //     ,.update_o        (cpu_sa_cdc_update_sync_r )
    //     ,.update_done_o   (sa_cdc_update_done_i_w   )
    // );

    assign cpu_sa_mem_rd_en_o_w    = '0 ;
    assign cpu_sa_mem_wr_en_o_w    = '0 ;
    assign cpu_sa_mem_wr_data_o_w  = '0 ;
    assign cpu_sa_mem_addr_o_w     = '0 ;
    assign cpu_sa_start_o_w        = '0 ;
    assign cpu_sa_conf_o_w         = '0 ;
    assign cpu_sa_select_o_w       = '0 ;
    assign cpu_sa_mem_addr_o_w     = '0 ;
    assign cpu_sa_select_o_r       = '0 ;
    assign cpu_sa_conf_o_r         = '0 ;
    assign cpu_spi_master_dat_o    = '0 ;
    assign cpu_spi_master_ack      = '0 ;

//--------------------- Tiles Memories-- --------------------//

    // this isolates the memories from the tiles
    assign ib_mem_cenb_stable = tile_to_mem_en ? ib_mem_cenb_hive : '1;
    assign wb_mem_cenb_stable = tile_to_mem_en ? wb_mem_cenb_hive : '1;
    assign ps_mem_cenb_stable = tile_to_mem_en ? ps_mem_cenb_hive : '1;
    assign ob_mem_cenb_stable = tile_to_mem_en ? ob_mem_cenb_hive : '1;

    // scan - cpu mux
    assign mux_ext_ib_cenb_i_w = (scan_cpu_ctl_en) ? ~cpu_sa_mem_wr_en_o_w[0]               : ext_ib_cenb_i_w;
    assign mux_ext_ib_wenb_i_w = (scan_cpu_ctl_en) ? 1'b0                                   : ext_ib_wenb_i_w; // cpu only writes this memory
    assign mux_ext_ib_addr_i_w = (scan_cpu_ctl_en) ? cpu_sa_mem_addr_o_w                    : ext_ib_addr_i_w;
    assign mux_ext_ib_data_i_w = (scan_cpu_ctl_en) ? {{24{1'b0}}, cpu_sa_mem_wr_data_o_w}   : ext_ib_data_i_w;

    assign mux_ext_wb_cenb_i_w = (scan_cpu_ctl_en) ? ~cpu_sa_mem_wr_en_o_w[1]               : ext_wb_cenb_i_w;
    assign mux_ext_wb_wenb_i_w = (scan_cpu_ctl_en) ? 1'b0                                   : ext_wb_wenb_i_w; // cpu only writes this memory
    assign mux_ext_wb_addr_i_w = (scan_cpu_ctl_en) ? cpu_sa_mem_addr_o_w                    : ext_wb_addr_i_w;
    assign mux_ext_wb_data_i_w = (scan_cpu_ctl_en) ? {{24{1'b0}}, cpu_sa_mem_wr_data_o_w}   : ext_wb_data_i_w;

    assign mux_ext_ps_cenb_i_w = (scan_cpu_ctl_en) ? ~cpu_sa_mem_wr_en_o_w[2]               : ext_ps_cenb_i_w;
    assign mux_ext_ps_wenb_i_w = (scan_cpu_ctl_en) ? 1'b0                                   : ext_ps_wenb_i_w; // cpu only writes this memory
    assign mux_ext_ps_addr_i_w = (scan_cpu_ctl_en) ? cpu_sa_mem_addr_o_w                    : ext_ps_addr_i_w;
    assign mux_ext_ps_data_i_w = (scan_cpu_ctl_en) ? {{24{1'b0}}, cpu_sa_mem_wr_data_o_w}   : ext_ps_data_i_w;

    assign mux_ext_ob_cenb_i_w = (scan_cpu_ctl_en) ? ~cpu_sa_mem_rd_en_o_w                  : ext_ob_cenb_i_w;
    assign mux_ext_ob_wenb_i_w = (scan_cpu_ctl_en) ? 1'b1                                   : ext_ob_wenb_i_w; // cpu only reads this memory
    assign mux_ext_ob_addr_i_w = (scan_cpu_ctl_en) ? cpu_sa_mem_addr_o_w                    : ext_ob_addr_i_w;
    assign mux_ext_ob_data_i_w = (scan_cpu_ctl_en) ? '0                                     : ext_ob_data_i_w;
    assign cpu_sa_mem_rd_data_i_w = ext_ob_data_o_w[31:0];

    tiles_mem tiles_mem_0 (
         .ext_clk_i         ( cpu_clk              )
        ,.tiles_clk_i       ( tile_clk_hive        )
        ,.ext_ib_cenb_i     ( mux_ext_ib_cenb_i_w  )
        ,.ext_ib_wenb_i     ( mux_ext_ib_wenb_i_w  )
        ,.ext_ib_addr_i     ( mux_ext_ib_addr_i_w  )
        ,.ext_ib_data_i     ( mux_ext_ib_data_i_w  )
        ,.ext_ib_data_o     ( ext_ib_data_o_w      )
        ,.tiles_ib_cenb_i   ( ib_mem_cenb_stable   )
        ,.tiles_ib_wenb_i   ( ib_mem_wenb_hive     )
        ,.tiles_ib_addr_i   ( ib_mem_addr_hive     )
        ,.tiles_ib_data_o   ( {ib_mem_data_ignored, ib_mem_data_o_w}      )
        ,.ext_wb_cenb_i     ( mux_ext_wb_cenb_i_w  )
        ,.ext_wb_wenb_i     ( mux_ext_wb_wenb_i_w  )
        ,.ext_wb_addr_i     ( mux_ext_wb_addr_i_w  )
        ,.ext_wb_data_i     ( mux_ext_wb_data_i_w  )
        ,.ext_wb_data_o     ( ext_wb_data_o_w      )
        ,.tiles_wb_cenb_i   ( wb_mem_cenb_stable   )
        ,.tiles_wb_wenb_i   ( wb_mem_wenb_hive     )
        ,.tiles_wb_addr_i   ( wb_mem_addr_hive     )
        ,.tiles_wb_data_o   ( {wb_mem_data_ignored, wb_mem_data_o_w}      )
        ,.ext_ob_cenb_i     ( mux_ext_ob_cenb_i_w  )
        ,.ext_ob_wenb_i     ( mux_ext_ob_wenb_i_w  )
        ,.ext_ob_addr_i     ( mux_ext_ob_addr_i_w  )
        ,.ext_ob_data_i     ( mux_ext_ob_data_i_w  )
        ,.ext_ob_data_o     ( ext_ob_data_o_w      )
        ,.tiles_ob_cenb_i   ( ob_mem_cenb_stable   )
        ,.tiles_ob_wenb_i   ( ob_mem_wenb_hive     )
        ,.tiles_ob_addr_i   ( ob_mem_addr_hive     )
        ,.tiles_ob_data_i   ( {24'd0, ob_mem_data_hive}     )
        ,.tiles_ob_data_o   ( {ob_mem_data_ignored, ob_mem_data_o_w}      )
        ,.ext_ps_cenb_i     ( mux_ext_ps_cenb_i_w  )
        ,.ext_ps_wenb_i     ( mux_ext_ps_wenb_i_w  )
        ,.ext_ps_addr_i     ( mux_ext_ps_addr_i_w  )
        ,.ext_ps_data_i     ( mux_ext_ps_data_i_w  )
        ,.ext_ps_data_o     ( ext_ps_data_o_w      )
        ,.tiles_ps_cenb_i   ( ps_mem_cenb_stable   )
        ,.tiles_ps_wenb_i   ( ps_mem_wenb_hive     )
        ,.tiles_ps_addr_i   ( ps_mem_addr_hive     )
        ,.tiles_ps_data_i   ( {24'd0, ps_mem_data_hive}     )
        ,.tiles_ps_data_o   ( {ps_mem_data_ignored, ps_mem_data_o_w }      )
        ,.mem_ib_unused_i   ( mem_ib_unused_i_w    )
        ,.mem_ib_unused_o   ( mem_ib_unused_o_w    )
        ,.mem_wb_unused_i   ( mem_wb_unused_i_w    )
        ,.mem_wb_unused_o   ( mem_wb_unused_o_w    )
        ,.mem_ob_unused_i   ( mem_ob_unused_i_w    )
        ,.mem_ob_unused_o   ( mem_ob_unused_o_w    )
        ,.mem_ps_unused_i   ( mem_ps_unused_i_w    )
        ,.mem_ps_unused_o   ( mem_ps_unused_o_w    )
    );

//-------------------- Tile Array Module --------------------//

    assign tiles_start          = (scan_cpu_ctl_en) ? cpu_sa_start_o_w  : scan_tiles_start      ;
    assign tiles_data_config    = (scan_cpu_ctl_en) ? cpu_sa_conf_o_r   : scan_tiles_data_config;
    assign tiles_block_sel_w    = (scan_cpu_ctl_en) ? cpu_sa_select_o_r : scan_tiles_block_sel_w;

    // Since start signal is comming from scan or the cpu, it needs to be synchronized. Why?
    signal_sync start_synchronizer (
         .clk_i             (tile_clk         )
        ,.nreset_async_i    (nreset_i_async   )
        ,.async_signal_i    (tiles_start      )
        ,.signal_sync_o     (tiles_start_sync )
    );

    // CKBD3 CLK_BUFF_ARRAY  ( .I(tile_clk), .Z(tile_clk_array)  );
    assign tile_clk_array = tile_clk;

    tiles_array tiles_0     (
      .clk_i                ( tile_clk_array      ),
      .rstn_async_i         ( nreset_i_async      ),
      .tiles_block_sel      ( tiles_block_sel_w   ),
      .clk_en_i             ( tiles_clk_en        ),
      .start_i              ( tiles_start_sync    ),
      .test_config_i        ( tiles_test_config   ),
      .data_config_i        ( tiles_data_config   ),
      .ob_mem_cenb_o        ( ob_mem_cenb_o_low   ),
      .ob_mem_wenb_o        ( ob_mem_wenb_o_low   ),
      .ob_mem_addr_o        ( ob_mem_addr_o_low   ),
      .ob_mem_data_o        ( ob_mem_data_o_low   ),
      .ob_mem_data_i        ( ob_mem_data_o_w     ),
      .ib_mem_cenb_o        ( ib_mem_cenb_o_low   ),
      .ib_mem_wenb_o        ( ib_mem_wenb_o_low   ),
      .ib_mem_addr_o        ( ib_mem_addr_o_low   ),
      .ib_mem_data_i        ( ib_mem_data_o_w     ),
      .wb_mem_cenb_o        ( wb_mem_cenb_o_low   ),
      .wb_mem_wenb_o        ( wb_mem_wenb_o_low   ),
      .wb_mem_addr_o        ( wb_mem_addr_o_low   ),
      .wb_mem_data_i        ( wb_mem_data_o_w     ),
      .ps_mem_cenb_o        ( ps_mem_cenb_o_low   ),
      .ps_mem_wenb_o        ( ps_mem_wenb_o_low   ),
      .ps_mem_addr_o        ( ps_mem_addr_o_low   ),
      .ps_mem_data_o        ( ps_mem_data_o_low   ),
      .ps_mem_data_i        ( ps_mem_data_o_w     ),
      .ext_en_i             ( tiles_ext_en        ),
      .ext_inputs_i         ( tiles_ext_inputs    ),
      .ext_result_o         ( ext_result_o_low    ),
      .ext_valid_o          ( ext_valid_o_low     ),
      .tiles_clk_en_o       ( dll_tiles_clk_en_low),
      .sample_clk_o         ( tiles_sample_clk    ),
      .done_o               ( done_o_low          )
    );

//-------------------- Level Shifter --------------------//
    // wrapper_lvl_new lvl0 (
    //     .ob_mem_cenb_i  ( ob_mem_cenb_o_low      ),
    //     .ob_mem_wenb_i  ( ob_mem_wenb_o_low      ),
    //     .ob_mem_addr_i  ( ob_mem_addr_o_low      ),
    //     .ob_mem_data_i  ( ob_mem_data_o_low      ),
    //     .ps_mem_cenb_i  ( ps_mem_cenb_o_low      ),
    //     .ps_mem_wenb_i  ( ps_mem_wenb_o_low      ),
    //     .ps_mem_addr_i  ( ps_mem_addr_o_low      ),
    //     .ps_mem_data_i  ( ps_mem_data_o_low      ),
    //     .wb_mem_cenb_i  ( wb_mem_cenb_o_low      ),
    //     .wb_mem_wenb_i  ( wb_mem_wenb_o_low      ),
    //     .wb_mem_addr_i  ( wb_mem_addr_o_low      ),
    //     .ib_mem_cenb_i  ( ib_mem_cenb_o_low      ),
    //     .ib_mem_wenb_i  ( ib_mem_wenb_o_low      ),
    //     .ib_mem_addr_i  ( ib_mem_addr_o_low      ),
    //     .ext_result_i   ( ext_result_o_low       ),
    //     .ext_valid_i    ( ext_valid_o_low        ),
    //     .done_i         ( done_o_low             ),
    //     .tiles_clk_en_i ( dll_tiles_clk_en_low   ),
    //     .sample_clk_i   ( tiles_sample_clk       ),
    //     .ob_mem_cenb_o  ( ob_mem_cenb_hive       ),
    //     .ob_mem_wenb_o  ( ob_mem_wenb_hive       ),
    //     .ob_mem_addr_o  ( ob_mem_addr_hive       ),
    //     .ob_mem_data_o  ( ob_mem_data_hive       ),
    //     .ps_mem_cenb_o  ( ps_mem_cenb_hive       ),
    //     .ps_mem_wenb_o  ( ps_mem_wenb_hive       ),
    //     .ps_mem_addr_o  ( ps_mem_addr_hive       ),
    //     .ps_mem_data_o  ( ps_mem_data_hive       ),
    //     .wb_mem_cenb_o  ( wb_mem_cenb_hive       ),
    //     .wb_mem_wenb_o  ( wb_mem_wenb_hive       ),
    //     .wb_mem_addr_o  ( wb_mem_addr_hive       ),
    //     .ib_mem_cenb_o  ( ib_mem_cenb_hive       ),
    //     .ib_mem_wenb_o  ( ib_mem_wenb_hive       ),
    //     .ib_mem_addr_o  ( ib_mem_addr_hive       ),
    //     .ext_result_o   ( ext_result_hive        ),
    //     .ext_valid_o    ( ext_valid_hive         ),
    //     .done_o         ( done_hive              ),
    //     .tiles_clk_en_o ( dll_tiles_clk_en_hive  ),
    //     .sample_clk_o   ( tiles_sample_clk_hive  )
    //     // .lvl_en         ( lvl0_tiles_en          )
    // );

    // TODO: insert level shifter
    // assign ob_mem_cenb_hive      = ob_mem_cenb_o_low;
    // assign ob_mem_wenb_hive      = ob_mem_wenb_o_low;
    // assign ob_mem_addr_hive      = ob_mem_addr_o_low;
    // assign ob_mem_data_hive      = ob_mem_data_o_low;
    // assign ps_mem_cenb_hive      = ps_mem_cenb_o_low;
    // assign ps_mem_wenb_hive      = ps_mem_wenb_o_low;
    // assign ps_mem_addr_hive      = ps_mem_addr_o_low;
    // assign ps_mem_data_hive      = ps_mem_data_o_low;
    // assign wb_mem_cenb_hive      = wb_mem_cenb_o_low;
    // assign wb_mem_wenb_hive      = wb_mem_wenb_o_low;
    // assign wb_mem_addr_hive      = wb_mem_addr_o_low;
    // assign ib_mem_cenb_hive      = ib_mem_cenb_o_low;
    // assign ib_mem_wenb_hive      = ib_mem_wenb_o_low;
    // assign ib_mem_addr_hive      = ib_mem_addr_o_low;
    // assign ext_result_hive       = ext_result_o_low;
    // assign ext_valid_hive        = ext_valid_o_low;
    // assign done_hive             = done_o_low;
    // assign dll_tiles_clk_en_hive = dll_tiles_clk_en_low;
    // assign tiles_sample_clk_hive = tiles_sample_clk;

    assign ob_mem_cenb_hive         = ob_mem_cenb_o_low    ;
    assign ob_mem_wenb_hive         = ob_mem_wenb_o_low    ;
    assign ob_mem_addr_hive         = ob_mem_addr_o_low    ;
    assign ob_mem_data_hive         = ob_mem_data_o_low    ;
    assign ps_mem_cenb_hive         = ps_mem_cenb_o_low    ;
    assign ps_mem_wenb_hive         = ps_mem_wenb_o_low    ;
    assign ps_mem_addr_hive         = ps_mem_addr_o_low    ;
    assign ps_mem_data_hive         = ps_mem_data_o_low    ;
    assign wb_mem_cenb_hive         = wb_mem_cenb_o_low    ;
    assign wb_mem_wenb_hive         = wb_mem_wenb_o_low    ;
    assign wb_mem_addr_hive         = wb_mem_addr_o_low    ;
    assign ib_mem_cenb_hive         = ib_mem_cenb_o_low    ;
    assign ib_mem_wenb_hive         = ib_mem_wenb_o_low    ;
    assign ib_mem_addr_hive         = ib_mem_addr_o_low    ;
    assign ext_result_hive          = ext_result_o_low     ;
    assign ext_valid_hive           = ext_valid_o_low      ;
    assign done_hive                = done_o_low           ;
    assign dll_tiles_clk_en_hive    = dll_tiles_clk_en_low ;
    assign tiles_sample_clk_hive    = tiles_sample_clk     ;

//------------------------- DLL -------------------------//
// DLL is not synthesizable on FPGA. Why is it okay to just remove it for emulation?
// Because there is a single voltage domain, so we don't need to use a DLL to align clock edges

    // CKBD3 CLK_BUFF_SAMPLE  ( .I(tile_clk_hive), .Z(clk_sample)  );
    assign tile_clk_hive    = tile_clk;
    assign clk_sample       = tile_clk_hive;

    // syn_dll dll0 (
    //     .clk_i(tile_clk)
    //     ,.clk_ref_i(tiles_sample_clk_hive[0])
    //     ,.clk_sample_i(clk_sample)
    //     ,.nreset_i_async(nreset_i_async)
    //     ,.closed_loop_en_i(dll0_closed_loop_en)
    //     ,.open_loop_ctl_i(dll0_open_loop_ctl)
    //     ,.cpol_ctl_i(dll0_cpol_ctl)
    //     ,.clk_o(tile_clk_hive)
    //     ,.scan_dll_register_o(dll0_scan_register)
    //     ,.dll_stable_o(dll0_stable)
    //     ,.lagging_o(dll0_lagging)
    //     ,.leading_o(dll0_leading)
    //     ,.bypass_i(dll0_bypass)
    //     ,.dll_cpol_o(dll0_scan_cpol)
    //     ,.cpol_bypass_i(dll0_scan_cpol_bypass)
    //     ,.sample_bypass_i   (dll0_sample_bypass     )
    //     ,.sample_ctl_i      (dll0_sample_ctl        )
    // );

    // dummy register to close timing with dll
    always_ff @(posedge tile_clk_hive) begin
        mem_dummy_dll_r <= ib_mem_data_ignored[0];
    end

// ------------------------ Scan chain --------------------//
// This is a special version of the scan chain that includes the SPI agent
// Hopefully you are familiar with the scan chain module from the setup assignment!

    logic nreset;
    logic r_sync;

    always_ff @(posedge cpu_clk or negedge nreset_i_async) begin
        if (!nreset_i_async) begin
            {nreset, r_sync} <= 2'b00;
        end else begin
            {nreset, r_sync} <= {r_sync,1'b1};
        end
    end

    scan_spi_agent scanspi0 (
        .nreset_i                               (nreset                 )
        ,.clk_i                                 (cpu_clk                )

        ,.scan_in                               (scan_in                )
        ,.update                                (update                 )
        ,.capture                               (capture                )
        ,.phi                                   (phi                    )
        ,.phi_bar                               (phi_bar                )
        ,.scan_out                              (scan_out               )

        ,.scan_clk_sel                          (scan_clk_sel           )
        ,.scan_clk_out_sel                      (scan_clk_out_sel       )
        ,.scan_clk_out_en                       (test_clk_en_o          )

        ,.spi_master_mosi_i                     (spi_master_mosi_i      )
        ,.spi_master_ss_i                       (spi_master_ss_i        )
        ,.spi_master_sck_i                      (spi_master_sck_i       )
        ,.spi_master_miso_o                     (spi_master_miso_o      )

        ,.cpu_spi_master_addr_o                 (cpu_spi_master_addr    )
        ,.cpu_spi_master_dat_o                  (cpu_spi_master_dat_i   )
        ,.cpu_spi_master_dat_i                  (cpu_spi_master_dat_o   )
        ,.cpu_spi_master_sel_o                  (cpu_spi_master_sel     )
        ,.cpu_spi_master_ack_i                  (cpu_spi_master_ack     )
        ,.cpu_spi_master_cyc_o                  (cpu_spi_master_cyc     )
        ,.cpu_spi_master_stb_o                  (cpu_spi_master_stb     )
        ,.cpu_spi_master_we_o                   (cpu_spi_master_we      )

        ,.scan_ro0_en                           (ro0_en                 )
        ,.scan_ro0_s                            (ro0_s                  )
        ,.scan_ro0_fine                         (ro0_fine               )
        ,.scan_ro1_en                           (ro1_en                 )
        ,.scan_ro1_s                            (ro1_s                  )
        ,.scan_ro1_fine                         (ro1_fine               )

        ,.scan_ro0_syn_en                       (ro0_syn_en             )
        ,.scan_ro0_syn_fine                     (ro0_syn_fine           )
        ,.scan_ro0_syn_div                      (ro0_syn_div            )
        ,.scan_ro1_syn_en                       (ro1_syn_en             )
        ,.scan_ro1_syn_fine                     (ro1_syn_fine           )
        ,.scan_ro1_syn_div                      (ro1_syn_div            )
        ,.scan_clk_sel_syn                      (scan_clk_sel_syn       )

        ,.dll0_closed_loop_en_o                 (dll0_closed_loop_en    )
        ,.dll0_open_loop_ctl_o                  (dll0_open_loop_ctl     )
        ,.dll0_cpol_ctl_o                       (dll0_cpol_ctl          )
        ,.dll0_scan_register_i                  (dll0_scan_register     )
        ,.dll0_stable_i                         (dll0_stable            )
        ,.dll0_lagging_i                        (dll0_lagging           )
        ,.dll0_leading_i                        (dll0_leading           )
        ,.dll0_bypass_o                         (dll0_bypass            )
        ,.dll0_scan_cpol_i                      (dll0_scan_cpol         )
        ,.dll0_scan_cpol_bypass_o               (dll0_scan_cpol_bypass  )
        ,.dll0_sample_bypass_i                  (dll0_sample_bypass     )
        ,.dll0_sample_ctl_i                     (dll0_sample_ctl        )
        // ,.lvl0_tile_en_o                        (lvl0_tiles_en          )

        ,.ext_ib_cenb_o                         (ext_ib_cenb_i_w        )
        ,.ext_ib_wenb_o                         (ext_ib_wenb_i_w        )
        ,.ext_ib_addr_o                         (ext_ib_addr_i_w        )
        ,.ext_ib_data_o                         (ext_ib_data_i_w        )
        ,.ext_ib_data_i                         (ext_ib_data_o_w        )

        ,.ext_wb_cenb_o                         (ext_wb_cenb_i_w        )
        ,.ext_wb_wenb_o                         (ext_wb_wenb_i_w        )
        ,.ext_wb_addr_o                         (ext_wb_addr_i_w        )
        ,.ext_wb_data_o                         (ext_wb_data_i_w        )
        ,.ext_wb_data_i                         (ext_wb_data_o_w        )

        ,.ext_ob_cenb_o                         (ext_ob_cenb_i_w        )
        ,.ext_ob_wenb_o                         (ext_ob_wenb_i_w        )
        ,.ext_ob_addr_o                         (ext_ob_addr_i_w        )
        ,.ext_ob_data_o                         (ext_ob_data_i_w        )
        ,.ext_ob_data_i                         (ext_ob_data_o_w        )

        ,.ext_ps_cenb_o                         (ext_ps_cenb_i_w        )
        ,.ext_ps_wenb_o                         (ext_ps_wenb_i_w        )
        ,.ext_ps_addr_o                         (ext_ps_addr_i_w        )
        ,.ext_ps_data_o                         (ext_ps_data_i_w        )
        ,.ext_ps_data_i                         (ext_ps_data_o_w        )

        ,.mem_ib_unused_i_o                     (mem_ib_unused_i_w      )
        ,.mem_ib_unused_o_i                     (mem_ib_unused_o_w      )
        ,.mem_wb_unused_i_o                     (mem_wb_unused_i_w      )
        ,.mem_wb_unused_o_i                     (mem_wb_unused_o_w      )
        ,.mem_ob_unused_i_o                     (mem_ob_unused_i_w      )
        ,.mem_ob_unused_o_i                     (mem_ob_unused_o_w      )
        ,.mem_ps_unused_i_o                     (mem_ps_unused_i_w      )
        ,.mem_ps_unused_o_i                     (mem_ps_unused_o_w      )

        ,.tiles_block_sel_o                     (scan_tiles_block_sel_w )
        ,.tile_clk_en_o                         (tiles_clk_en           )

        ,.tiles_start_o                         (scan_tiles_start       )
        ,.tiles_ext_en_o                        (tiles_ext_en           )
        ,.tiles_test_config_o                   (tiles_test_config      )
        ,.tiles_data_config_o                   (scan_tiles_data_config )
        ,.tiles_ext_inputs_o                    (tiles_ext_inputs       )
        ,.tiles_ext_result_i                    (ext_result_hive        )
        ,.tiles_ext_valid_i                     (ext_valid_hive         )
        ,.tiles_done_i                          (done_hive              )
        ,.tile_to_mem_en_o                      (tile_to_mem_en         )
        ,.cpu_ctl_en_o                          (scan_cpu_ctl_en        )

        ,.mem_cpu_unused_i_o                    (mem_cpu_unused_i       )
        ,.mem_cpu_unused_o_i                    (mem_cpu_unused_o       )
        ,.scan_mem_dummy_dll_i                  (mem_dummy_dll_r        )
    );

endmodule
