// `include "global_constants.svh"

module tiles_mem #(
    parameter MEM_WIDTH = 32,
    parameter MEM_SIZE  = 512
)
(
     input                              ext_clk_i
    ,input                              tiles_clk_i

    ,input  logic                       ext_ib_cenb_i
    ,input  logic                       ext_ib_wenb_i
    ,input  logic [FIFO_ADDR_WIDTH-1:0] ext_ib_addr_i
    ,input  logic [FIFO_DATA_WIDTH-1:0] ext_ib_data_i
    ,output logic [FIFO_DATA_WIDTH-1:0] ext_ib_data_o

    ,input  logic                       tiles_ib_cenb_i
    ,input  logic                       tiles_ib_wenb_i
    ,input  logic [FIFO_ADDR_WIDTH-1:0] tiles_ib_addr_i
    ,output logic [FIFO_DATA_WIDTH-1:0] tiles_ib_data_o

    ,input  logic                       ext_wb_cenb_i
    ,input  logic                       ext_wb_wenb_i
    ,input  logic [FIFO_ADDR_WIDTH-1:0] ext_wb_addr_i
    ,input  logic [FIFO_DATA_WIDTH-1:0] ext_wb_data_i
    ,output logic [FIFO_DATA_WIDTH-1:0] ext_wb_data_o

    ,input  logic                       tiles_wb_cenb_i
    ,input  logic                       tiles_wb_wenb_i
    ,input  logic [FIFO_ADDR_WIDTH-1:0] tiles_wb_addr_i
    ,output logic [FIFO_DATA_WIDTH-1:0] tiles_wb_data_o

    ,input  logic                       ext_ob_cenb_i
    ,input  logic                       ext_ob_wenb_i
    ,input  logic [FIFO_ADDR_WIDTH-1:0] ext_ob_addr_i
    ,input  logic [FIFO_DATA_WIDTH-1:0] ext_ob_data_i
    ,output logic [FIFO_DATA_WIDTH-1:0] ext_ob_data_o

    ,input  logic                       tiles_ob_cenb_i
    ,input  logic                       tiles_ob_wenb_i
    ,input  logic [FIFO_ADDR_WIDTH-1:0] tiles_ob_addr_i
    ,input  logic [FIFO_DATA_WIDTH-1:0] tiles_ob_data_i
    ,output logic [FIFO_DATA_WIDTH-1:0] tiles_ob_data_o

    ,input  logic                       ext_ps_cenb_i
    ,input  logic                       ext_ps_wenb_i
    ,input  logic [FIFO_ADDR_WIDTH-1:0] ext_ps_addr_i
    ,input  logic [FIFO_DATA_WIDTH-1:0] ext_ps_data_i
    ,output logic [FIFO_DATA_WIDTH-1:0] ext_ps_data_o

    ,input  logic                       tiles_ps_cenb_i
    ,input  logic                       tiles_ps_wenb_i
    ,input  logic [FIFO_ADDR_WIDTH-1:0] tiles_ps_addr_i
    ,input  logic [FIFO_DATA_WIDTH-1:0] tiles_ps_data_i
    ,output logic [FIFO_DATA_WIDTH-1:0] tiles_ps_data_o

    // Scan Memory Interface
    ,input  tiles_mem_512_unused_in_t   mem_ib_unused_i
    ,output tiles_mem_512_unused_out_t  mem_ib_unused_o
    ,input  tiles_mem_512_unused_in_t   mem_wb_unused_i
    ,output tiles_mem_512_unused_out_t  mem_wb_unused_o
    ,input  tiles_mem_512_unused_in_t   mem_ob_unused_i
    ,output tiles_mem_512_unused_out_t  mem_ob_unused_o
    ,input  tiles_mem_512_unused_in_t   mem_ps_unused_i
    ,output tiles_mem_512_unused_out_t  mem_ps_unused_o

);

    // Read only memories
    logic [FIFO_DATA_WIDTH-1:0] tiles_ib_data_i;
    logic [FIFO_DATA_WIDTH-1:0] tiles_wb_data_i;

    assign tiles_ib_data_i = '0;
    assign tiles_wb_data_i = '0;

    // Inputs buffer memory
    // RAM_DP_56B_512_AR1 mem_ib (
    //     // PORT A
    //      .CLKA  (ext_clk_i             )
    //     ,.CENA  (ext_ib_cenb_i         )
    //     ,.WENA  (ext_ib_wenb_i         )
    //     ,.AA    (ext_ib_addr_i         )
    //     ,.DA    (ext_ib_data_i         )
    //     ,.QA    (ext_ib_data_o         )
        
    //     // PORT B
    //     ,.CLKB  (tiles_clk_i           )
    //     ,.CENB  (tiles_ib_cenb_i       )
    //     ,.WENB  (tiles_ib_wenb_i       )
    //     ,.AB    (tiles_ib_addr_i       )
    //     ,.DB    (tiles_ib_data_i       )
    //     ,.QB    (tiles_ib_data_o       )

    //     // Unused inputs
    //     ,.EMAA  (mem_ib_unused_i.EMAA  )  //(3'b010)
    //     ,.EMAB  (mem_ib_unused_i.EMAB  )  //(3'b010)
    //     ,.TENA  (mem_ib_unused_i.TENA  )  //(1'b1)
    //     ,.BENA  (mem_ib_unused_i.BENA  )  //(1'b1) 
    //     ,.TCENA (mem_ib_unused_i.TCENA )  //(1'b1)
    //     ,.TWENA (mem_ib_unused_i.TWENA )  //(1'b1)
    //     ,.TAA   (mem_ib_unused_i.TAA   )  //('0)
    //     ,.TDA   (mem_ib_unused_i.TDA   )  //('0)
    //     ,.TQA   (mem_ib_unused_i.TQA   )  //('0)
    //     ,.TENB  (mem_ib_unused_i.TENB  )  //(1'b1)
    //     ,.BENB  (mem_ib_unused_i.BENB  )  //(1'b1) 
    //     ,.TCENB (mem_ib_unused_i.TCENB )  //(1'b1)
    //     ,.TWENB (mem_ib_unused_i.TWENB )  //(1'b1)
    //     ,.TAB   (mem_ib_unused_i.TAB   )  //('0)
    //     ,.TDB   (mem_ib_unused_i.TDB   )  //('0)
    //     ,.TQB   (mem_ib_unused_i.TQB   )  //('0)
    //     ,.RETN  (mem_ib_unused_i.RETN  )  //(1'b1)
    //     // Unused outputs
    //     ,.CENYA (mem_ib_unused_o.CENYA )
    //     ,.WENYA (mem_ib_unused_o.WENYA )
    //     ,.AYA   (mem_ib_unused_o.AYA   )
    //     ,.DYA   (mem_ib_unused_o.DYA   )
    //     ,.CENYB (mem_ib_unused_o.CENYB )
    //     ,.WENYB (mem_ib_unused_o.WENYB )
    //     ,.AYB   (mem_ib_unused_o.AYB   )
    //     ,.DYB   (mem_ib_unused_o.DYB   )
	// );

    // Inputs buffer memory
    mem_emulator #(
        .WIDTH(MEM_WIDTH), .SIZE(MEM_SIZE)
    ) mem_ib (
        // PORT A
         .pa_clk_i      (ext_clk_i          )
        ,.pa_cenb_i     (ext_ib_cenb_i      )
        ,.pa_wenb_i     (ext_ib_wenb_i      )
        ,.pa_addr_i     (ext_ib_addr_i      )
        ,.pa_d_i        (ext_ib_data_i      )
        ,.pa_q_o        (ext_ib_data_o      )
        
        // PORT B
        ,.pb_clk_i      (tiles_clk_i        )
        ,.pb_cenb_i     (tiles_ib_cenb_i    )
        ,.pb_wenb_i     (tiles_ib_wenb_i    )
        ,.pb_addr_i     (tiles_ib_addr_i    )
        ,.pb_d_i        (tiles_ib_data_i    )
        ,.pb_q_o        (tiles_ib_data_o    )
	);

    // Weights buffer memory
    // RAM_DP_56B_512_AR1 mem_wb (
    //     // PORT A
    //      .CLKA  (ext_clk_i             )
    //     ,.CENA  (ext_wb_cenb_i         )
    //     ,.WENA  (ext_wb_wenb_i         )
    //     ,.AA    (ext_wb_addr_i         )
    //     ,.DA    (ext_wb_data_i         )
    //     ,.QA    (ext_wb_data_o         )
        
    //     // PORT B
    //     ,.CLKB  (tiles_clk_i           )
    //     ,.CENB  (tiles_wb_cenb_i       )
    //     ,.WENB  (tiles_wb_wenb_i       )
    //     ,.AB    (tiles_wb_addr_i       )
    //     ,.DB    (tiles_wb_data_i       )
    //     ,.QB    (tiles_wb_data_o       )

    //     // Unused inputs
    //     ,.EMAA  (mem_wb_unused_i.EMAA  )  //(3'b010)
    //     ,.EMAB  (mem_wb_unused_i.EMAB  )  //(3'b010)
    //     ,.TENA  (mem_wb_unused_i.TENA  )  //(1'b1)
    //     ,.BENA  (mem_wb_unused_i.BENA  )  //(1'b1) 
    //     ,.TCENA (mem_wb_unused_i.TCENA )  //(1'b1)
    //     ,.TWENA (mem_wb_unused_i.TWENA )  //(1'b1)
    //     ,.TAA   (mem_wb_unused_i.TAA   )  //('0)
    //     ,.TDA   (mem_wb_unused_i.TDA   )  //('0)
    //     ,.TQA   (mem_wb_unused_i.TQA   )  //('0)
    //     ,.TENB  (mem_wb_unused_i.TENB  )  //(1'b1)
    //     ,.BENB  (mem_wb_unused_i.BENB  )  //(1'b1) 
    //     ,.TCENB (mem_wb_unused_i.TCENB )  //(1'b1)
    //     ,.TWENB (mem_wb_unused_i.TWENB )  //(1'b1)
    //     ,.TAB   (mem_wb_unused_i.TAB   )  //('0)
    //     ,.TDB   (mem_wb_unused_i.TDB   )  //('0)
    //     ,.TQB   (mem_wb_unused_i.TQB   )  //('0)
    //     ,.RETN  (mem_wb_unused_i.RETN  )  //(1'b1)
    //     // Unused outputs
    //     ,.CENYA (mem_wb_unused_o.CENYA )
    //     ,.WENYA (mem_wb_unused_o.WENYA )
    //     ,.AYA   (mem_wb_unused_o.AYA   )
    //     ,.DYA   (mem_wb_unused_o.DYA   )
    //     ,.CENYB (mem_wb_unused_o.CENYB )
    //     ,.WENYB (mem_wb_unused_o.WENYB )
    //     ,.AYB   (mem_wb_unused_o.AYB   )
    //     ,.DYB   (mem_wb_unused_o.DYB   )
	// );

    mem_emulator #(
        .WIDTH(MEM_WIDTH), .SIZE(MEM_SIZE)
    ) mem_wb (
        // PORT A
         .pa_clk_i      (ext_clk_i          )
        ,.pa_cenb_i     (ext_wb_cenb_i      )
        ,.pa_wenb_i     (ext_wb_wenb_i      )
        ,.pa_addr_i     (ext_wb_addr_i      )
        ,.pa_d_i        (ext_wb_data_i      )
        ,.pa_q_o        (ext_wb_data_o      )
        
        // PORT B
        ,.pb_clk_i      (tiles_clk_i        )
        ,.pb_cenb_i     (tiles_wb_cenb_i    )
        ,.pb_wenb_i     (tiles_wb_wenb_i    )
        ,.pb_addr_i     (tiles_wb_addr_i    )
        ,.pb_d_i        (tiles_wb_data_i    )
        ,.pb_q_o        (tiles_wb_data_o    )
	);

    // Outputs buffer memory
    // RAM_DP_56B_512_AR1 mem_ob (
    //     // PORT A
    //      .CLKA  (ext_clk_i             )
    //     ,.CENA  (ext_ob_cenb_i         )
    //     ,.WENA  (ext_ob_wenb_i         )
    //     ,.AA    (ext_ob_addr_i         )
    //     ,.DA    (ext_ob_data_i         )
    //     ,.QA    (ext_ob_data_o         )
        
    //     // PORT B
    //     ,.CLKB  (tiles_clk_i           )
    //     ,.CENB  (tiles_ob_cenb_i       )
    //     ,.WENB  (tiles_ob_wenb_i       )
    //     ,.AB    (tiles_ob_addr_i       )
    //     ,.DB    (tiles_ob_data_i       )
    //     ,.QB    (tiles_ob_data_o       )

    //     // Unused inputs
    //     ,.EMAA  (mem_ob_unused_i.EMAA  )  //(3'b010)
    //     ,.EMAB  (mem_ob_unused_i.EMAB  )  //(3'b010)
    //     ,.TENA  (mem_ob_unused_i.TENA  )  //(1'b1)
    //     ,.BENA  (mem_ob_unused_i.BENA  )  //(1'b1) 
    //     ,.TCENA (mem_ob_unused_i.TCENA )  //(1'b1)
    //     ,.TWENA (mem_ob_unused_i.TWENA )  //(1'b1)
    //     ,.TAA   (mem_ob_unused_i.TAA   )  //('0)
    //     ,.TDA   (mem_ob_unused_i.TDA   )  //('0)
    //     ,.TQA   (mem_ob_unused_i.TQA   )  //('0)
    //     ,.TENB  (mem_ob_unused_i.TENB  )  //(1'b1)
    //     ,.BENB  (mem_ob_unused_i.BENB  )  //(1'b1) 
    //     ,.TCENB (mem_ob_unused_i.TCENB )  //(1'b1)
    //     ,.TWENB (mem_ob_unused_i.TWENB )  //(1'b1)
    //     ,.TAB   (mem_ob_unused_i.TAB   )  //('0)
    //     ,.TDB   (mem_ob_unused_i.TDB   )  //('0)
    //     ,.TQB   (mem_ob_unused_i.TQB   )  //('0)
    //     ,.RETN  (mem_ob_unused_i.RETN  )  //(1'b1)
    //     // Unused outputs
    //     ,.CENYA (mem_ob_unused_o.CENYA )
    //     ,.WENYA (mem_ob_unused_o.WENYA )
    //     ,.AYA   (mem_ob_unused_o.AYA   )
    //     ,.DYA   (mem_ob_unused_o.DYA   )
    //     ,.CENYB (mem_ob_unused_o.CENYB )
    //     ,.WENYB (mem_ob_unused_o.WENYB )
    //     ,.AYB   (mem_ob_unused_o.AYB   )
    //     ,.DYB   (mem_ob_unused_o.DYB   )
	// );

    mem_emulator #(
        .WIDTH(MEM_WIDTH), .SIZE(MEM_SIZE)
    ) mem_ob (
        // PORT A
         .pa_clk_i      (ext_clk_i          )
        ,.pa_cenb_i     (ext_ob_cenb_i      )
        ,.pa_wenb_i     (ext_ob_wenb_i      )
        ,.pa_addr_i     (ext_ob_addr_i      )
        ,.pa_d_i        (ext_ob_data_i      )
        ,.pa_q_o        (ext_ob_data_o      )
        
        // PORT B
        ,.pb_clk_i      (tiles_clk_i        )
        ,.pb_cenb_i     (tiles_ob_cenb_i    )
        ,.pb_wenb_i     (tiles_ob_wenb_i    )
        ,.pb_addr_i     (tiles_ob_addr_i    )
        ,.pb_d_i        (tiles_ob_data_i    )
        ,.pb_q_o        (tiles_ob_data_o    )
	);

    // Partial sum buffer memory
    // RAM_DP_56B_512_AR1 mem_ps (
    //     // PORT A
    //      .CLKA  (ext_clk_i             )
    //     ,.CENA  (ext_ps_cenb_i         )
    //     ,.WENA  (ext_ps_wenb_i         )
    //     ,.AA    (ext_ps_addr_i         )
    //     ,.DA    (ext_ps_data_i         )
    //     ,.QA    (ext_ps_data_o         )
        
    //     // PORT B
    //     ,.CLKB  (tiles_clk_i           )
    //     ,.CENB  (tiles_ps_cenb_i       )
    //     ,.WENB  (tiles_ps_wenb_i       )
    //     ,.AB    (tiles_ps_addr_i       )
    //     ,.DB    (tiles_ps_data_i       )
    //     ,.QB    (tiles_ps_data_o       )

    //     // Unused inputs
    //     ,.EMAA  (mem_ps_unused_i.EMAA  )  //(3'b010)
    //     ,.EMAB  (mem_ps_unused_i.EMAB  )  //(3'b010)
    //     ,.TENA  (mem_ps_unused_i.TENA  )  //(1'b1)
    //     ,.BENA  (mem_ps_unused_i.BENA  )  //(1'b1) 
    //     ,.TCENA (mem_ps_unused_i.TCENA )  //(1'b1)
    //     ,.TWENA (mem_ps_unused_i.TWENA )  //(1'b1)
    //     ,.TAA   (mem_ps_unused_i.TAA   )  //('0)
    //     ,.TDA   (mem_ps_unused_i.TDA   )  //('0)
    //     ,.TQA   (mem_ps_unused_i.TQA   )  //('0)
    //     ,.TENB  (mem_ps_unused_i.TENB  )  //(1'b1)
    //     ,.BENB  (mem_ps_unused_i.BENB  )  //(1'b1) 
    //     ,.TCENB (mem_ps_unused_i.TCENB )  //(1'b1)
    //     ,.TWENB (mem_ps_unused_i.TWENB )  //(1'b1)
    //     ,.TAB   (mem_ps_unused_i.TAB   )  //('0)
    //     ,.TDB   (mem_ps_unused_i.TDB   )  //('0)
    //     ,.TQB   (mem_ps_unused_i.TQB   )  //('0)
    //     ,.RETN  (mem_ps_unused_i.RETN  )  //(1'b1)
    //     // Unused outputs
    //     ,.CENYA (mem_ps_unused_o.CENYA )
    //     ,.WENYA (mem_ps_unused_o.WENYA )
    //     ,.AYA   (mem_ps_unused_o.AYA   )
    //     ,.DYA   (mem_ps_unused_o.DYA   )
    //     ,.CENYB (mem_ps_unused_o.CENYB )
    //     ,.WENYB (mem_ps_unused_o.WENYB )
    //     ,.AYB   (mem_ps_unused_o.AYB   )
    //     ,.DYB   (mem_ps_unused_o.DYB   )
	// );

    mem_emulator #(
        .WIDTH(MEM_WIDTH), .SIZE(MEM_SIZE)
    ) mem_ps (
        // PORT A
         .pa_clk_i      (ext_clk_i          )
        ,.pa_cenb_i     (ext_ps_cenb_i      )
        ,.pa_wenb_i     (ext_ps_wenb_i      )
        ,.pa_addr_i     (ext_ps_addr_i      )
        ,.pa_d_i        (ext_ps_data_i      )
        ,.pa_q_o        (ext_ps_data_o      )
        
        // PORT B
        ,.pb_clk_i      (tiles_clk_i        )
        ,.pb_cenb_i     (tiles_ps_cenb_i    )
        ,.pb_wenb_i     (tiles_ps_wenb_i    )
        ,.pb_addr_i     (tiles_ps_addr_i    )
        ,.pb_d_i        (tiles_ps_data_i    )
        ,.pb_q_o        (tiles_ps_data_o    )
	);

    assign mem_ib_unused_o = '0;
    assign mem_wb_unused_o = '0;
    assign mem_ob_unused_o = '0;
    assign mem_ps_unused_o = '0;

endmodule
