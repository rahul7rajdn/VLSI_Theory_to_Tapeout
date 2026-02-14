module tiles_array #(
    parameter TILES_NUM=15,
    parameter WIDTH=8,
    parameter ROW=4,
    parameter COL=4,
    parameter W_SIZE=512,
    parameter I_SIZE=512,
    parameter O_SIZE=512,
    parameter MEM_R_WIDTH  = WIDTH * ( ROW ),
    parameter MEM_C_WIDTH  = WIDTH * ( COL ),
    parameter DRIVER_WIDTH  = WIDTH * ( ROW + COL )
  ) (
  input  logic                          clk_i,          // clock signal
  input  logic                          rstn_async_i,   // active low reset signal
  input  logic [$clog2(TILES_NUM)-1:0]  tiles_block_sel,// tiles block select
  input  logic                          clk_en_i,       // tiles clock enable
  input  logic                          start_i,        // active high start calculation, must reset back to 0 first to start a new calculation
  input  logic [69:0]                   test_config_i,  // test controls
  input  logic [57:0]                   data_config_i,  // data controls
  // output buffer memory
  output  logic                         ob_mem_cenb_o,  // memory enable, active low
  output  logic                         ob_mem_wenb_o,  // write enable, active low
  output  logic [$clog2(O_SIZE)-1:0]    ob_mem_addr_o,  // address
  input   logic [MEM_C_WIDTH-1:0]       ob_mem_data_i,  // input data
  output  logic [MEM_C_WIDTH-1:0]       ob_mem_data_o,  // output data
  // input buffer memory
  output  logic                         ib_mem_cenb_o,  // memory enable, active low
  output  logic                         ib_mem_wenb_o,  // write enable, active low
  output  logic [$clog2(I_SIZE)-1:0]    ib_mem_addr_o,  // address
  input   logic [MEM_R_WIDTH-1:0]       ib_mem_data_i,  // input data
  // weights buffer memory
  output  logic                         wb_mem_cenb_o,  // memory enable, active low
  output  logic                         wb_mem_wenb_o,  // write enable, active low
  output  logic [$clog2(W_SIZE)-1:0]    wb_mem_addr_o,  // address
  input   logic [MEM_C_WIDTH-1:0]       wb_mem_data_i,  // input data
  // partial sum buffer memory
  output  logic                         ps_mem_cenb_o,  // memory enable, active low
  output  logic                         ps_mem_wenb_o,  // write enable, active low
  output  logic [$clog2(W_SIZE)-1:0]    ps_mem_addr_o,  // address
  input   logic [MEM_C_WIDTH-1:0]       ps_mem_data_i,  // input data
  output  logic [MEM_C_WIDTH-1:0]       ps_mem_data_o,  // output data
  // external mode
  input  logic                          ext_en_i,       // external mode enable, acitve high
  input  logic [97:0]                   ext_inputs_i,   // external inputs
  output logic [DRIVER_WIDTH-1:0]       ext_result_o,   // external outputs
  output logic                          ext_valid_o,    // external valid output
  // done
  output logic [TILES_NUM-1:0]          tiles_clk_en_o, //
  output logic [TILES_NUM-1:0]          sample_clk_o,   //
  output logic                          dll_dummy_o,    //
  output logic                          done_o          // active high finish signal, goes to 1 after reset
);

    // tile outputs
    logic                       ob_mem_cenb_o_tiles [TILES_NUM-1:0];
    logic                       ob_mem_wenb_o_tiles [TILES_NUM-1:0];
    logic [$clog2(O_SIZE)-1:0]  ob_mem_addr_o_tiles [TILES_NUM-1:0];
    logic [MEM_C_WIDTH-1:0]     ob_mem_data_o_tiles [TILES_NUM-1:0];
    logic                       ps_mem_cenb_o_tiles [TILES_NUM-1:0];
    logic                       ps_mem_wenb_o_tiles [TILES_NUM-1:0];
    logic [$clog2(W_SIZE)-1:0]  ps_mem_addr_o_tiles [TILES_NUM-1:0];
    logic [MEM_C_WIDTH-1:0]     ps_mem_data_o_tiles [TILES_NUM-1:0];
    logic                       wb_mem_cenb_o_tiles [TILES_NUM-1:0];
    logic                       wb_mem_wenb_o_tiles [TILES_NUM-1:0];
    logic [$clog2(W_SIZE)-1:0]  wb_mem_addr_o_tiles [TILES_NUM-1:0];
    logic                       ib_mem_cenb_o_tiles [TILES_NUM-1:0];
    logic                       ib_mem_wenb_o_tiles [TILES_NUM-1:0];
    logic [$clog2(I_SIZE)-1:0]  ib_mem_addr_o_tiles [TILES_NUM-1:0];
    logic [63:0]                ext_result_o_tiles  [TILES_NUM-1:0];
    logic                       ext_valid_o_tiles   [TILES_NUM-1:0];
    logic                       done_o_tiles        [TILES_NUM-1:0];

    // tile block selection
    logic [TILES_NUM-1:0] tiles_clk_en;

    logic                       dll_dummies_r      [TILES_NUM-1:0];

    // One hot decoder
    always_comb begin
      tiles_clk_en = '0;
      if (tiles_block_sel < TILES_NUM ) begin
          tiles_clk_en[tiles_block_sel] = clk_en_i;
      end
    end

    // matrix_mult_wrapper_00 tile_00 (
    //   .clk_i                ( clk_i                     ),
    //   .rstn_async_i         ( rstn_async_i              ),
    //   .en_i                 ( tiles_clk_en       [0]    ),
    //   .start_i              ( start_i                   ),
    //   .test_config_i        ( test_config_i             ),
    //   .data_config_i        ( data_config_i             ),
    //   .ob_mem_cenb_o        ( ob_mem_cenb_o_tiles[0]    ),
    //   .ob_mem_wenb_o        ( ob_mem_wenb_o_tiles[0]    ),
    //   .ob_mem_addr_o        ( ob_mem_addr_o_tiles[0]    ),
    //   .ob_mem_data_o        ( ob_mem_data_o_tiles[0]    ),
    //   .ob_mem_data_i        ( ob_mem_data_i             ),
    //   .ib_mem_cenb_o        ( ib_mem_cenb_o_tiles[0]    ),
    //   .ib_mem_wenb_o        ( ib_mem_wenb_o_tiles[0]    ),
    //   .ib_mem_addr_o        ( ib_mem_addr_o_tiles[0]    ),
    //   .ib_mem_data_i        ( ib_mem_data_i             ),
    //   .wb_mem_cenb_o        ( wb_mem_cenb_o_tiles[0]    ),
    //   .wb_mem_wenb_o        ( wb_mem_wenb_o_tiles[0]    ),
    //   .wb_mem_addr_o        ( wb_mem_addr_o_tiles[0]    ),
    //   .wb_mem_data_i        ( wb_mem_data_i             ),
    //   .ps_mem_cenb_o        ( ps_mem_cenb_o_tiles[0]    ),
    //   .ps_mem_wenb_o        ( ps_mem_wenb_o_tiles[0]    ),
    //   .ps_mem_addr_o        ( ps_mem_addr_o_tiles[0]    ),
    //   .ps_mem_data_o        ( ps_mem_data_o_tiles[0]    ),
    //   .ps_mem_data_i        ( ps_mem_data_i             ),
    //   .ext_en_i             ( ext_en_i                  ),
    //   .ext_inputs_i         ( ext_inputs_i              ),
    //   .ext_result_o         ( ext_result_o_tiles [0]    ),
    //   .ext_valid_o          ( ext_valid_o_tiles  [0]    ),
    //   .done_o               ( done_o_tiles       [0]    )
    //   // .sample_clk_o         ( sample_clk_o       [0]    )
    // );

    assign ob_mem_cenb_o_tiles[0]  = '1;
    assign ob_mem_wenb_o_tiles[0]  = '1;
    assign ob_mem_addr_o_tiles[0]  = '0;
    assign ob_mem_data_o_tiles[0]  = '0;
    assign ib_mem_cenb_o_tiles[0]  = '1;
    assign ib_mem_wenb_o_tiles[0]  = '1;
    assign ib_mem_addr_o_tiles[0]  = '0;
    assign wb_mem_cenb_o_tiles[0]  = '1;
    assign wb_mem_wenb_o_tiles[0]  = '1;
    assign wb_mem_addr_o_tiles[0]  = '0;
    assign ps_mem_cenb_o_tiles[0]  = '1;
    assign ps_mem_wenb_o_tiles[0]  = '1;
    assign ps_mem_addr_o_tiles[0]  = '0;
    assign ps_mem_data_o_tiles[0]  = '0;
    assign ext_result_o_tiles [0]  = '0;
    assign ext_valid_o_tiles  [0]  = '0;
    assign done_o_tiles       [0]  = '0;

    // matrix_mult_wrapper_01 tile_01 (
    //   .clk_i                ( clk_i                     ),
    //   .rstn_async_i         ( rstn_async_i              ),
    //   .en_i                 ( tiles_clk_en       [1]    ),
    //   .start_i              ( start_i                   ),
    //   .test_config_i        ( test_config_i             ),
    //   .data_config_i        ( data_config_i             ),
    //   .ob_mem_cenb_o        ( ob_mem_cenb_o_tiles[1]    ),
    //   .ob_mem_wenb_o        ( ob_mem_wenb_o_tiles[1]    ),
    //   .ob_mem_addr_o        ( ob_mem_addr_o_tiles[1]    ),
    //   .ob_mem_data_o        ( ob_mem_data_o_tiles[1]    ),
    //   .ob_mem_data_i        ( ob_mem_data_i             ),
    //   .ib_mem_cenb_o        ( ib_mem_cenb_o_tiles[1]    ),
    //   .ib_mem_wenb_o        ( ib_mem_wenb_o_tiles[1]    ),
    //   .ib_mem_addr_o        ( ib_mem_addr_o_tiles[1]    ),
    //   .ib_mem_data_i        ( ib_mem_data_i             ),
    //   .wb_mem_cenb_o        ( wb_mem_cenb_o_tiles[1]    ),
    //   .wb_mem_wenb_o        ( wb_mem_wenb_o_tiles[1]    ),
    //   .wb_mem_addr_o        ( wb_mem_addr_o_tiles[1]    ),
    //   .wb_mem_data_i        ( wb_mem_data_i             ),
    //   // .ps_mem_cenb_o        ( ps_mem_cenb_o_tiles[1]    ),
    //   // .ps_mem_wenb_o        ( ps_mem_wenb_o_tiles[1]    ),
    //   // .ps_mem_addr_o        ( ps_mem_addr_o_tiles[1]    ),
    //   // .ps_mem_data_o        ( ps_mem_data_o_tiles[1]    ),
    //   // .ps_mem_data_i        ( ps_mem_data_i             ),
    //   .ext_en_i             ( ext_en_i                  ),
    //   .ext_inputs_i         ( ext_inputs_i              ),
    //   .ext_result_o         ( ext_result_o_tiles [1]    ),
    //   .ext_valid_o          ( ext_valid_o_tiles  [1]    ),
    //   .done_o               ( done_o_tiles       [1]    )
    //   // .sample_clk_o         ( sample_clk_o       [1]    )
    // );

    assign ob_mem_cenb_o_tiles[1]  = '1;
    assign ob_mem_wenb_o_tiles[1]  = '1;
    assign ob_mem_addr_o_tiles[1]  = '0;
    assign ob_mem_data_o_tiles[1]  = '0;
    assign ib_mem_cenb_o_tiles[1]  = '1;
    assign ib_mem_wenb_o_tiles[1]  = '1;
    assign ib_mem_addr_o_tiles[1]  = '0;
    assign wb_mem_cenb_o_tiles[1]  = '1;
    assign wb_mem_wenb_o_tiles[1]  = '1;
    assign wb_mem_addr_o_tiles[1]  = '0;
    assign ext_result_o_tiles [1]  = '0;
    assign ext_valid_o_tiles  [1]  = '0;
    assign done_o_tiles       [1]  = '0;

    // matrix_mult_wrapper_02 tile_02 (
    //   .clk_i                ( clk_i                     ),
    //   .rstn_async_i         ( rstn_async_i              ),
    //   .en_i                 ( tiles_clk_en       [2]    ),
    //   .start_i              ( start_i                   ),
    //   .test_config_i        ( test_config_i             ),
    //   .data_config_i        ( data_config_i             ),
    //   .ob_mem_cenb_o        ( ob_mem_cenb_o_tiles[2]    ),
    //   .ob_mem_wenb_o        ( ob_mem_wenb_o_tiles[2]    ),
    //   .ob_mem_addr_o        ( ob_mem_addr_o_tiles[2]    ),
    //   .ob_mem_data_o        ( ob_mem_data_o_tiles[2]    ),
    //   .ob_mem_data_i        ( ob_mem_data_i             ),
    //   .ib_mem_cenb_o        ( ib_mem_cenb_o_tiles[2]    ),
    //   .ib_mem_wenb_o        ( ib_mem_wenb_o_tiles[2]    ),
    //   .ib_mem_addr_o        ( ib_mem_addr_o_tiles[2]    ),
    //   .ib_mem_data_i        ( ib_mem_data_i             ),
    //   .wb_mem_cenb_o        ( wb_mem_cenb_o_tiles[2]    ),
    //   .wb_mem_wenb_o        ( wb_mem_wenb_o_tiles[2]    ),
    //   .wb_mem_addr_o        ( wb_mem_addr_o_tiles[2]    ),
    //   .wb_mem_data_i        ( wb_mem_data_i             ),
    //   // .ps_mem_cenb_o        ( ps_mem_cenb_o_tiles[2]    ),
    //   // .ps_mem_wenb_o        ( ps_mem_wenb_o_tiles[2]    ),
    //   // .ps_mem_addr_o        ( ps_mem_addr_o_tiles[2]    ),
    //   // .ps_mem_data_o        ( ps_mem_data_o_tiles[2]    ),
    //   // .ps_mem_data_i        ( ps_mem_data_i             ),
    //   .ext_en_i             ( ext_en_i                  ),
    //   .ext_inputs_i         ( ext_inputs_i              ),
    //   .ext_result_o         ( ext_result_o_tiles [2]    ),
    //   .ext_valid_o          ( ext_valid_o_tiles  [2]    ),
    //   .done_o               ( done_o_tiles       [2]    )
    //   // .sample_clk_o         ( sample_clk_o       [2]    )
    // );

    assign ob_mem_cenb_o_tiles[2]  = '1;
    assign ob_mem_wenb_o_tiles[2]  = '1;
    assign ob_mem_addr_o_tiles[2]  = '0;
    assign ob_mem_data_o_tiles[2]  = '0;
    assign ib_mem_cenb_o_tiles[2]  = '1;
    assign ib_mem_wenb_o_tiles[2]  = '1;
    assign ib_mem_addr_o_tiles[2]  = '0;
    assign wb_mem_cenb_o_tiles[2]  = '1;
    assign wb_mem_wenb_o_tiles[2]  = '1;
    assign wb_mem_addr_o_tiles[2]  = '0;
    assign ext_result_o_tiles [2]  = '0;
    assign ext_valid_o_tiles  [2]  = '0;
    assign done_o_tiles       [2]  = '0;

    // matrix_mult_wrapper_03 tile_03 (
    //   .clk_i                ( clk_i                     ),
    //   .rstn_async_i         ( rstn_async_i              ),
    //   .en_i                 ( tiles_clk_en       [3]    ),
    //   .start_i              ( start_i                   ),
    //   .test_config_i        ( test_config_i             ),
    //   .data_config_i        ( data_config_i             ),
    //   .ob_mem_cenb_o        ( ob_mem_cenb_o_tiles[3]    ),
    //   .ob_mem_wenb_o        ( ob_mem_wenb_o_tiles[3]    ),
    //   .ob_mem_addr_o        ( ob_mem_addr_o_tiles[3]    ),
    //   .ob_mem_data_o        ( ob_mem_data_o_tiles[3]    ),
    //   .ob_mem_data_i        ( ob_mem_data_i             ),
    //   .ib_mem_cenb_o        ( ib_mem_cenb_o_tiles[3]    ),
    //   .ib_mem_wenb_o        ( ib_mem_wenb_o_tiles[3]    ),
    //   .ib_mem_addr_o        ( ib_mem_addr_o_tiles[3]    ),
    //   .ib_mem_data_i        ( ib_mem_data_i             ),
    //   .wb_mem_cenb_o        ( wb_mem_cenb_o_tiles[3]    ),
    //   .wb_mem_wenb_o        ( wb_mem_wenb_o_tiles[3]    ),
    //   .wb_mem_addr_o        ( wb_mem_addr_o_tiles[3]    ),
    //   .wb_mem_data_i        ( wb_mem_data_i             ),
    //   // .ps_mem_cenb_o        ( ps_mem_cenb_o_tiles[3]    ),
    //   // .ps_mem_wenb_o        ( ps_mem_wenb_o_tiles[3]    ),
    //   // .ps_mem_addr_o        ( ps_mem_addr_o_tiles[3]    ),
    //   // .ps_mem_data_o        ( ps_mem_data_o_tiles[3]    ),
    //   // .ps_mem_data_i        ( ps_mem_data_i             ),
    //   .ext_en_i             ( ext_en_i                  ),
    //   .ext_inputs_i         ( ext_inputs_i              ),
    //   .ext_result_o         ( ext_result_o_tiles [3]    ),
    //   .ext_valid_o          ( ext_valid_o_tiles  [3]    ),
    //   .done_o               ( done_o_tiles       [3]    )
    //   // .sample_clk_o         ( sample_clk_o       [3]    )
    // );


    assign ob_mem_cenb_o_tiles[3]  = '1;
    assign ob_mem_wenb_o_tiles[3]  = '1;
    assign ob_mem_addr_o_tiles[3]  = '0;
    assign ob_mem_data_o_tiles[3]  = '0;
    assign ib_mem_cenb_o_tiles[3]  = '1;
    assign ib_mem_wenb_o_tiles[3]  = '1;
    assign ib_mem_addr_o_tiles[3]  = '0;
    assign wb_mem_cenb_o_tiles[3]  = '1;
    assign wb_mem_wenb_o_tiles[3]  = '1;
    assign wb_mem_addr_o_tiles[3]  = '0;
    assign ext_result_o_tiles [3]  = '0;
    assign ext_valid_o_tiles  [3]  = '0;
    assign done_o_tiles       [3]  = '0;

    // matrix_mult_wrapper_04 tile_04 (
    //   .clk_i                ( clk_i                     ),
    //   .rstn_async_i         ( rstn_async_i              ),
    //   .en_i                 ( tiles_clk_en       [4]    ),
    //   .start_i              ( start_i                   ),
    //   .test_config_i        ( test_config_i             ),
    //   .data_config_i        ( data_config_i             ),
    //   .ob_mem_cenb_o        ( ob_mem_cenb_o_tiles[4]    ),
    //   .ob_mem_wenb_o        ( ob_mem_wenb_o_tiles[4]    ),
    //   .ob_mem_addr_o        ( ob_mem_addr_o_tiles[4]    ),
    //   .ob_mem_data_o        ( ob_mem_data_o_tiles[4]    ),
    //   .ob_mem_data_i        ( ob_mem_data_i             ),
    //   .ib_mem_cenb_o        ( ib_mem_cenb_o_tiles[4]    ),
    //   .ib_mem_wenb_o        ( ib_mem_wenb_o_tiles[4]    ),
    //   .ib_mem_addr_o        ( ib_mem_addr_o_tiles[4]    ),
    //   .ib_mem_data_i        ( ib_mem_data_i             ),
    //   .wb_mem_cenb_o        ( wb_mem_cenb_o_tiles[4]    ),
    //   .wb_mem_wenb_o        ( wb_mem_wenb_o_tiles[4]    ),
    //   .wb_mem_addr_o        ( wb_mem_addr_o_tiles[4]    ),
    //   .wb_mem_data_i        ( wb_mem_data_i             ),
    //   .ps_mem_cenb_o        ( ps_mem_cenb_o_tiles[4]    ),
    //   .ps_mem_wenb_o        ( ps_mem_wenb_o_tiles[4]    ),
    //   .ps_mem_addr_o        ( ps_mem_addr_o_tiles[4]    ),
    //   .ps_mem_data_o        ( ps_mem_data_o_tiles[4]    ),
    //   .ps_mem_data_i        ( ps_mem_data_i             ),
    //   .ext_en_i             ( ext_en_i                  ),
    //   .ext_inputs_i         ( ext_inputs_i              ),
    //   .ext_result_o         ( ext_result_o_tiles [4]    ),
    //   .ext_valid_o          ( ext_valid_o_tiles  [4]    ),
    //   .done_o               ( done_o_tiles       [4]    )
    //   // .sample_clk_o         ( sample_clk_o       [4]    )
    // );


    assign ob_mem_cenb_o_tiles[4]  = '1;
    assign ob_mem_wenb_o_tiles[4]  = '1;
    assign ob_mem_addr_o_tiles[4]  = '0;
    assign ob_mem_data_o_tiles[4]  = '0;
    assign ib_mem_cenb_o_tiles[4]  = '1;
    assign ib_mem_wenb_o_tiles[4]  = '1;
    assign ib_mem_addr_o_tiles[4]  = '0;
    assign wb_mem_cenb_o_tiles[4]  = '1;
    assign wb_mem_wenb_o_tiles[4]  = '1;
    assign wb_mem_addr_o_tiles[4]  = '0;
    assign ps_mem_cenb_o_tiles[4]  = '1;
    assign ps_mem_wenb_o_tiles[4]  = '1;
    assign ps_mem_addr_o_tiles[4]  = '0;
    assign ps_mem_data_o_tiles[4]  = '0;
    assign ext_result_o_tiles [4]  = '0;
    assign ext_valid_o_tiles  [4]  = '0;
    assign done_o_tiles       [4]  = '0;

    // matrix_mult_wrapper_05 tile_05 (
    //   .clk_i                ( clk_i                     ),
    //   .rstn_async_i         ( rstn_async_i              ),
    //   .en_i                 ( tiles_clk_en       [5]    ),
    //   .start_i              ( start_i                   ),
    //   .test_config_i        ( test_config_i             ),
    //   .data_config_i        ( data_config_i             ),
    //   .ob_mem_cenb_o        ( ob_mem_cenb_o_tiles[5]    ),
    //   .ob_mem_wenb_o        ( ob_mem_wenb_o_tiles[5]    ),
    //   .ob_mem_addr_o        ( ob_mem_addr_o_tiles[5]    ),
    //   .ob_mem_data_o        ( ob_mem_data_o_tiles[5]    ),
    //   .ob_mem_data_i        ( ob_mem_data_i             ),
    //   .ib_mem_cenb_o        ( ib_mem_cenb_o_tiles[5]    ),
    //   .ib_mem_wenb_o        ( ib_mem_wenb_o_tiles[5]    ),
    //   .ib_mem_addr_o        ( ib_mem_addr_o_tiles[5]    ),
    //   .ib_mem_data_i        ( ib_mem_data_i             ),
    //   .wb_mem_cenb_o        ( wb_mem_cenb_o_tiles[5]    ),
    //   .wb_mem_wenb_o        ( wb_mem_wenb_o_tiles[5]    ),
    //   .wb_mem_addr_o        ( wb_mem_addr_o_tiles[5]    ),
    //   .wb_mem_data_i        ( wb_mem_data_i             ),
    //   // .ps_mem_cenb_o        ( ps_mem_cenb_o_tiles[5]    ),
    //   // .ps_mem_wenb_o        ( ps_mem_wenb_o_tiles[5]    ),
    //   // .ps_mem_addr_o        ( ps_mem_addr_o_tiles[5]    ),
    //   // .ps_mem_data_o        ( ps_mem_data_o_tiles[5]    ),
    //   // .ps_mem_data_i        ( ps_mem_data_i             ),
    //   .ext_en_i             ( ext_en_i                  ),
    //   .ext_inputs_i         ( ext_inputs_i              ),
    //   .ext_result_o         ( ext_result_o_tiles [5]    ),
    //   .ext_valid_o          ( ext_valid_o_tiles  [5]    ),
    //   .done_o               ( done_o_tiles       [5]    )
    //   // .sample_clk_o         ( sample_clk_o       [5]    )
    // );

    assign ob_mem_cenb_o_tiles[5]  = '1;
    assign ob_mem_wenb_o_tiles[5]  = '1;
    assign ob_mem_addr_o_tiles[5]  = '0;
    assign ob_mem_data_o_tiles[5]  = '0;
    assign ib_mem_cenb_o_tiles[5]  = '1;
    assign ib_mem_wenb_o_tiles[5]  = '1;
    assign ib_mem_addr_o_tiles[5]  = '0;
    assign wb_mem_cenb_o_tiles[5]  = '1;
    assign wb_mem_wenb_o_tiles[5]  = '1;
    assign wb_mem_addr_o_tiles[5]  = '0;
    assign ext_result_o_tiles [5]  = '0;
    assign ext_valid_o_tiles  [5]  = '0;
    assign done_o_tiles       [5]  = '0;

    // matrix_mult_wrapper_06 tile_06 (
    //   .clk_i                ( clk_i                     ),
    //   .rstn_async_i         ( rstn_async_i              ),
    //   .en_i                 ( tiles_clk_en       [6]    ),
    //   .start_i              ( start_i                   ),
    //   .test_config_i        ( test_config_i             ),
    //   .data_config_i        ( data_config_i             ),
    //   .ob_mem_cenb_o        ( ob_mem_cenb_o_tiles[6]    ),
    //   .ob_mem_wenb_o        ( ob_mem_wenb_o_tiles[6]    ),
    //   .ob_mem_addr_o        ( ob_mem_addr_o_tiles[6]    ),
    //   .ob_mem_data_o        ( ob_mem_data_o_tiles[6]    ),
    //   .ob_mem_data_i        ( ob_mem_data_i             ),
    //   .ib_mem_cenb_o        ( ib_mem_cenb_o_tiles[6]    ),
    //   .ib_mem_wenb_o        ( ib_mem_wenb_o_tiles[6]    ),
    //   .ib_mem_addr_o        ( ib_mem_addr_o_tiles[6]    ),
    //   .ib_mem_data_i        ( ib_mem_data_i             ),
    //   .wb_mem_cenb_o        ( wb_mem_cenb_o_tiles[6]    ),
    //   .wb_mem_wenb_o        ( wb_mem_wenb_o_tiles[6]    ),
    //   .wb_mem_addr_o        ( wb_mem_addr_o_tiles[6]    ),
    //   .wb_mem_data_i        ( wb_mem_data_i             ),
    //   // .ps_mem_cenb_o        ( ps_mem_cenb_o_tiles[6]    ),
    //   // .ps_mem_wenb_o        ( ps_mem_wenb_o_tiles[6]    ),
    //   // .ps_mem_addr_o        ( ps_mem_addr_o_tiles[6]    ),
    //   // .ps_mem_data_o        ( ps_mem_data_o_tiles[6]    ),
    //   // .ps_mem_data_i        ( ps_mem_data_i             ),
    //   .ext_en_i             ( ext_en_i                  ),
    //   .ext_inputs_i         ( ext_inputs_i              ),
    //   .ext_result_o         ( ext_result_o_tiles [6]    ),
    //   .ext_valid_o          ( ext_valid_o_tiles  [6]    ),
    //   .done_o               ( done_o_tiles       [6]    )
    //   // .sample_clk_o         ( sample_clk_o       [6]    )
    // );

    assign ob_mem_cenb_o_tiles[6]  = '1;
    assign ob_mem_wenb_o_tiles[6]  = '1;
    assign ob_mem_addr_o_tiles[6]  = '0;
    assign ob_mem_data_o_tiles[6]  = '0;
    assign ib_mem_cenb_o_tiles[6]  = '1;
    assign ib_mem_wenb_o_tiles[6]  = '1;
    assign ib_mem_addr_o_tiles[6]  = '0;
    assign wb_mem_cenb_o_tiles[6]  = '1;
    assign wb_mem_wenb_o_tiles[6]  = '1;
    assign wb_mem_addr_o_tiles[6]  = '0;
    assign ext_result_o_tiles [6]  = '0;
    assign ext_valid_o_tiles  [6]  = '0;
    assign done_o_tiles       [6]  = '0;

    // matrix_mult_wrapper_07 tile_07 (
    //   .clk_i                ( clk_i                     ),
    //   .rstn_async_i         ( rstn_async_i              ),
    //   .en_i                 ( tiles_clk_en       [7]    ),
    //   .start_i              ( start_i                   ),
    //   .test_config_i        ( test_config_i             ),
    //   .data_config_i        ( data_config_i             ),
    //   .ob_mem_cenb_o        ( ob_mem_cenb_o_tiles[7]    ),
    //   .ob_mem_wenb_o        ( ob_mem_wenb_o_tiles[7]    ),
    //   .ob_mem_addr_o        ( ob_mem_addr_o_tiles[7]    ),
    //   .ob_mem_data_o        ( ob_mem_data_o_tiles[7]    ),
    //   .ob_mem_data_i        ( ob_mem_data_i             ),
    //   .ib_mem_cenb_o        ( ib_mem_cenb_o_tiles[7]    ),
    //   .ib_mem_wenb_o        ( ib_mem_wenb_o_tiles[7]    ),
    //   .ib_mem_addr_o        ( ib_mem_addr_o_tiles[7]    ),
    //   .ib_mem_data_i        ( ib_mem_data_i             ),
    //   .wb_mem_cenb_o        ( wb_mem_cenb_o_tiles[7]    ),
    //   .wb_mem_wenb_o        ( wb_mem_wenb_o_tiles[7]    ),
    //   .wb_mem_addr_o        ( wb_mem_addr_o_tiles[7]    ),
    //   .wb_mem_data_i        ( wb_mem_data_i             ),
    //   // .ps_mem_cenb_o        ( ps_mem_cenb_o_tiles[7]    ),
    //   // .ps_mem_wenb_o        ( ps_mem_wenb_o_tiles[7]    ),
    //   // .ps_mem_addr_o        ( ps_mem_addr_o_tiles[7]    ),
    //   // .ps_mem_data_o        ( ps_mem_data_o_tiles[7]    ),
    //   // .ps_mem_data_i        ( ps_mem_data_i             ),
    //   .ext_en_i             ( ext_en_i                  ),
    //   .ext_inputs_i         ( ext_inputs_i              ),
    //   .ext_result_o         ( ext_result_o_tiles [7]    ),
    //   .ext_valid_o          ( ext_valid_o_tiles  [7]    ),
    //   .done_o               ( done_o_tiles       [7]    )
    //   // .sample_clk_o         ( sample_clk_o       [7]    )
    // );

    assign ob_mem_cenb_o_tiles[7]  = '1;
    assign ob_mem_wenb_o_tiles[7]  = '1;
    assign ob_mem_addr_o_tiles[7]  = '0;
    assign ob_mem_data_o_tiles[7]  = '0;
    assign ib_mem_cenb_o_tiles[7]  = '1;
    assign ib_mem_wenb_o_tiles[7]  = '1;
    assign ib_mem_addr_o_tiles[7]  = '0;
    assign wb_mem_cenb_o_tiles[7]  = '1;
    assign wb_mem_wenb_o_tiles[7]  = '1;
    assign wb_mem_addr_o_tiles[7]  = '0;
    assign ext_result_o_tiles [7]  = '0;
    assign ext_valid_o_tiles  [7]  = '0;
    assign done_o_tiles       [7]  = '0;

    // matrix_mult_wrapper_08 tile_08 (
    //   .clk_i                ( clk_i                     ),
    //   .rstn_async_i         ( rstn_async_i              ),
    //   .en_i                 ( tiles_clk_en       [8]    ),
    //   .start_i              ( start_i                   ),
    //   .test_config_i        ( test_config_i             ),
    //   .data_config_i        ( data_config_i             ),
    //   .ob_mem_cenb_o        ( ob_mem_cenb_o_tiles[8]    ),
    //   .ob_mem_wenb_o        ( ob_mem_wenb_o_tiles[8]    ),
    //   .ob_mem_addr_o        ( ob_mem_addr_o_tiles[8]    ),
    //   .ob_mem_data_o        ( ob_mem_data_o_tiles[8]    ),
    //   .ob_mem_data_i        ( ob_mem_data_i             ),
    //   .ib_mem_cenb_o        ( ib_mem_cenb_o_tiles[8]    ),
    //   .ib_mem_wenb_o        ( ib_mem_wenb_o_tiles[8]    ),
    //   .ib_mem_addr_o        ( ib_mem_addr_o_tiles[8]    ),
    //   .ib_mem_data_i        ( ib_mem_data_i             ),
    //   .wb_mem_cenb_o        ( wb_mem_cenb_o_tiles[8]    ),
    //   .wb_mem_wenb_o        ( wb_mem_wenb_o_tiles[8]    ),
    //   .wb_mem_addr_o        ( wb_mem_addr_o_tiles[8]    ),
    //   .wb_mem_data_i        ( wb_mem_data_i             ),
    //   // .ps_mem_cenb_o        ( ps_mem_cenb_o_tiles[8]    ),
    //   // .ps_mem_wenb_o        ( ps_mem_wenb_o_tiles[8]    ),
    //   // .ps_mem_addr_o        ( ps_mem_addr_o_tiles[8]    ),
    //   // .ps_mem_data_o        ( ps_mem_data_o_tiles[8]    ),
    //   // .ps_mem_data_i        ( ps_mem_data_i             ),
    //   .ext_en_i             ( ext_en_i                  ),
    //   .ext_inputs_i         ( ext_inputs_i              ),
    //   .ext_result_o         ( ext_result_o_tiles [8]    ),
    //   .ext_valid_o          ( ext_valid_o_tiles  [8]    ),
    //   .done_o               ( done_o_tiles       [8]    )
    //   // .sample_clk_o         ( sample_clk_o       [8]    )
    // );

    assign ob_mem_cenb_o_tiles[8]  = '1;
    assign ob_mem_wenb_o_tiles[8]  = '1;
    assign ob_mem_addr_o_tiles[8]  = '0;
    assign ob_mem_data_o_tiles[8]  = '0;
    assign ib_mem_cenb_o_tiles[8]  = '1;
    assign ib_mem_wenb_o_tiles[8]  = '1;
    assign ib_mem_addr_o_tiles[8]  = '0;
    assign wb_mem_cenb_o_tiles[8]  = '1;
    assign wb_mem_wenb_o_tiles[8]  = '1;
    assign wb_mem_addr_o_tiles[8]  = '0;
    assign ext_result_o_tiles [8]  = '0;
    assign ext_valid_o_tiles  [8]  = '0;
    assign done_o_tiles       [8]  = '0;

    // matrix_mult_wrapper_09 tile_09 (
    //   .clk_i                ( clk_i                     ),
    //   .rstn_async_i         ( rstn_async_i              ),
    //   .en_i                 ( tiles_clk_en       [9]    ),
    //   .start_i              ( start_i                   ),
    //   .test_config_i        ( test_config_i             ),
    //   .data_config_i        ( data_config_i             ),
    //   .ob_mem_cenb_o        ( ob_mem_cenb_o_tiles[9]    ),
    //   .ob_mem_wenb_o        ( ob_mem_wenb_o_tiles[9]    ),
    //   .ob_mem_addr_o        ( ob_mem_addr_o_tiles[9]    ),
    //   .ob_mem_data_o        ( ob_mem_data_o_tiles[9]    ),
    //   .ob_mem_data_i        ( ob_mem_data_i             ),
    //   .ib_mem_cenb_o        ( ib_mem_cenb_o_tiles[9]    ),
    //   .ib_mem_wenb_o        ( ib_mem_wenb_o_tiles[9]    ),
    //   .ib_mem_addr_o        ( ib_mem_addr_o_tiles[9]    ),
    //   .ib_mem_data_i        ( ib_mem_data_i             ),
    //   .wb_mem_cenb_o        ( wb_mem_cenb_o_tiles[9]    ),
    //   .wb_mem_wenb_o        ( wb_mem_wenb_o_tiles[9]    ),
    //   .wb_mem_addr_o        ( wb_mem_addr_o_tiles[9]    ),
    //   .wb_mem_data_i        ( wb_mem_data_i             ),
    //   // .ps_mem_cenb_o        ( ps_mem_cenb_o_tiles[9]    ),
    //   // .ps_mem_wenb_o        ( ps_mem_wenb_o_tiles[9]    ),
    //   // .ps_mem_addr_o        ( ps_mem_addr_o_tiles[9]    ),
    //   // .ps_mem_data_o        ( ps_mem_data_o_tiles[9]    ),
    //   // .ps_mem_data_i        ( ps_mem_data_i             ),
    //   .ext_en_i             ( ext_en_i                  ),
    //   .ext_inputs_i         ( ext_inputs_i              ),
    //   .ext_result_o         ( ext_result_o_tiles [9]    ),
    //   .ext_valid_o          ( ext_valid_o_tiles  [9]    ),
    //   .done_o               ( done_o_tiles       [9]    )
    //   // .sample_clk_o         ( sample_clk_o       [9]    )
    // );


    assign ob_mem_cenb_o_tiles[9]  = '1;
    assign ob_mem_wenb_o_tiles[9]  = '1;
    assign ob_mem_addr_o_tiles[9]  = '0;
    assign ob_mem_data_o_tiles[9]  = '0;
    assign ib_mem_cenb_o_tiles[9]  = '1;
    assign ib_mem_wenb_o_tiles[9]  = '1;
    assign ib_mem_addr_o_tiles[9]  = '0;
    assign wb_mem_cenb_o_tiles[9]  = '1;
    assign wb_mem_wenb_o_tiles[9]  = '1;
    assign wb_mem_addr_o_tiles[9]  = '0;
    assign ext_result_o_tiles [9]  = '0;
    assign ext_valid_o_tiles  [9]  = '0;
    assign done_o_tiles       [9]  = '0;

    // matrix_mult_wrapper_10 tile_10 (
    //   .clk_i                ( clk_i                     ),
    //   .rstn_async_i         ( rstn_async_i              ),
    //   .en_i                 ( tiles_clk_en       [10]    ),
    //   .start_i              ( start_i                   ),
    //   .test_config_i        ( test_config_i             ),
    //   .data_config_i        ( data_config_i             ),
    //   .ob_mem_cenb_o        ( ob_mem_cenb_o_tiles[10]    ),
    //   .ob_mem_wenb_o        ( ob_mem_wenb_o_tiles[10]    ),
    //   .ob_mem_addr_o        ( ob_mem_addr_o_tiles[10]    ),
    //   .ob_mem_data_o        ( ob_mem_data_o_tiles[10]    ),
    //   .ob_mem_data_i        ( ob_mem_data_i             ),
    //   .ib_mem_cenb_o        ( ib_mem_cenb_o_tiles[10]    ),
    //   .ib_mem_wenb_o        ( ib_mem_wenb_o_tiles[10]    ),
    //   .ib_mem_addr_o        ( ib_mem_addr_o_tiles[10]    ),
    //   .ib_mem_data_i        ( ib_mem_data_i             ),
    //   .wb_mem_cenb_o        ( wb_mem_cenb_o_tiles[10]    ),
    //   .wb_mem_wenb_o        ( wb_mem_wenb_o_tiles[10]    ),
    //   .wb_mem_addr_o        ( wb_mem_addr_o_tiles[10]    ),
    //   .wb_mem_data_i        ( wb_mem_data_i             ),
    //   // .ps_mem_cenb_o        ( ps_mem_cenb_o_tiles[10]    ),
    //   // .ps_mem_wenb_o        ( ps_mem_wenb_o_tiles[10]    ),
    //   // .ps_mem_addr_o        ( ps_mem_addr_o_tiles[10]    ),
    //   // .ps_mem_data_o        ( ps_mem_data_o_tiles[10]    ),
    //   // .ps_mem_data_i        ( ps_mem_data_i             ),
    //   .ext_en_i             ( ext_en_i                  ),
    //   .ext_inputs_i         ( ext_inputs_i              ),
    //   .ext_result_o         ( ext_result_o_tiles [10]    ),
    //   .ext_valid_o          ( ext_valid_o_tiles  [10]    ),
    //   .done_o               ( done_o_tiles       [10]    )
    //   // .sample_clk_o         ( sample_clk_o       [10]    )
    // );

    assign ob_mem_cenb_o_tiles[10]  = '1;
    assign ob_mem_wenb_o_tiles[10]  = '1;
    assign ob_mem_addr_o_tiles[10]  = '0;
    assign ob_mem_data_o_tiles[10]  = '0;
    assign ib_mem_cenb_o_tiles[10]  = '1;
    assign ib_mem_wenb_o_tiles[10]  = '1;
    assign ib_mem_addr_o_tiles[10]  = '0;
    assign wb_mem_cenb_o_tiles[10]  = '1;
    assign wb_mem_wenb_o_tiles[10]  = '1;
    assign wb_mem_addr_o_tiles[10]  = '0;
    assign ext_result_o_tiles [10]  = '0;
    assign ext_valid_o_tiles  [10]  = '0;
    assign done_o_tiles       [10]  = '0;

    // matrix_mult_wrapper_11 tile_11 (
    //   .clk_i                ( clk_i                     ),
    //   .rstn_async_i         ( rstn_async_i              ),
    //   .en_i                 ( tiles_clk_en       [11]    ),
    //   .start_i              ( start_i                   ),
    //   .test_config_i        ( test_config_i             ),
    //   .data_config_i        ( data_config_i             ),
    //   .ob_mem_cenb_o        ( ob_mem_cenb_o_tiles[11]    ),
    //   .ob_mem_wenb_o        ( ob_mem_wenb_o_tiles[11]    ),
    //   .ob_mem_addr_o        ( ob_mem_addr_o_tiles[11]    ),
    //   .ob_mem_data_o        ( ob_mem_data_o_tiles[11]    ),
    //   .ob_mem_data_i        ( ob_mem_data_i             ),
    //   .ib_mem_cenb_o        ( ib_mem_cenb_o_tiles[11]    ),
    //   .ib_mem_wenb_o        ( ib_mem_wenb_o_tiles[11]    ),
    //   .ib_mem_addr_o        ( ib_mem_addr_o_tiles[11]    ),
    //   .ib_mem_data_i        ( ib_mem_data_i             ),
    //   .wb_mem_cenb_o        ( wb_mem_cenb_o_tiles[11]    ),
    //   .wb_mem_wenb_o        ( wb_mem_wenb_o_tiles[11]    ),
    //   .wb_mem_addr_o        ( wb_mem_addr_o_tiles[11]    ),
    //   .wb_mem_data_i        ( wb_mem_data_i             ),
    //   // .ps_mem_cenb_o        ( ps_mem_cenb_o_tiles[11]    ),
    //   // .ps_mem_wenb_o        ( ps_mem_wenb_o_tiles[11]    ),
    //   // .ps_mem_addr_o        ( ps_mem_addr_o_tiles[11]    ),
    //   // .ps_mem_data_o        ( ps_mem_data_o_tiles[11]    ),
    //   // .ps_mem_data_i        ( ps_mem_data_i             ),
    //   .ext_en_i             ( ext_en_i                  ),
    //   .ext_inputs_i         ( ext_inputs_i              ),
    //   .ext_result_o         ( ext_result_o_tiles [11]    ),
    //   .ext_valid_o          ( ext_valid_o_tiles  [11]    ),
    //   .done_o               ( done_o_tiles       [11]    )
    //   // .sample_clk_o         ( sample_clk_o       [11]    )
    // );

    assign ob_mem_cenb_o_tiles[11]  = '1;
    assign ob_mem_wenb_o_tiles[11]  = '1;
    assign ob_mem_addr_o_tiles[11]  = '0;
    assign ob_mem_data_o_tiles[11]  = '0;
    assign ib_mem_cenb_o_tiles[11]  = '1;
    assign ib_mem_wenb_o_tiles[11]  = '1;
    assign ib_mem_addr_o_tiles[11]  = '0;
    assign wb_mem_cenb_o_tiles[11]  = '1;
    assign wb_mem_wenb_o_tiles[11]  = '1;
    assign wb_mem_addr_o_tiles[11]  = '0;
    assign ext_result_o_tiles [11]  = '0;
    assign ext_valid_o_tiles  [11]  = '0;
    assign done_o_tiles       [11]  = '0;

    // matrix_mult_wrapper_12 tile_12 (
    //   .clk_i                ( clk_i                     ),
    //   .rstn_async_i         ( rstn_async_i              ),
    //   .en_i                 ( tiles_clk_en       [12]    ),
    //   .start_i              ( start_i                   ),
    //   .test_config_i        ( test_config_i             ),
    //   .data_config_i        ( data_config_i             ),
    //   .ob_mem_cenb_o        ( ob_mem_cenb_o_tiles[12]    ),
    //   .ob_mem_wenb_o        ( ob_mem_wenb_o_tiles[12]    ),
    //   .ob_mem_addr_o        ( ob_mem_addr_o_tiles[12]    ),
    //   .ob_mem_data_o        ( ob_mem_data_o_tiles[12]    ),
    //   .ob_mem_data_i        ( ob_mem_data_i             ),
    //   .ib_mem_cenb_o        ( ib_mem_cenb_o_tiles[12]    ),
    //   .ib_mem_wenb_o        ( ib_mem_wenb_o_tiles[12]    ),
    //   .ib_mem_addr_o        ( ib_mem_addr_o_tiles[12]    ),
    //   .ib_mem_data_i        ( ib_mem_data_i             ),
    //   .wb_mem_cenb_o        ( wb_mem_cenb_o_tiles[12]    ),
    //   .wb_mem_wenb_o        ( wb_mem_wenb_o_tiles[12]    ),
    //   .wb_mem_addr_o        ( wb_mem_addr_o_tiles[12]    ),
    //   .wb_mem_data_i        ( wb_mem_data_i             ),
    //   .ps_mem_cenb_o        ( ps_mem_cenb_o_tiles[12]    ),
    //   .ps_mem_wenb_o        ( ps_mem_wenb_o_tiles[12]    ),
    //   .ps_mem_addr_o        ( ps_mem_addr_o_tiles[12]    ),
    //   .ps_mem_data_o        ( ps_mem_data_o_tiles[12]    ),
    //   .ps_mem_data_i        ( ps_mem_data_i             ),
    //   .ext_en_i             ( ext_en_i                  ),
    //   .ext_inputs_i         ( ext_inputs_i              ),
    //   .ext_result_o         ( ext_result_o_tiles [12]    ),
    //   .ext_valid_o          ( ext_valid_o_tiles  [12]    ),
    //   .done_o               ( done_o_tiles       [12]    )
    //   // .sample_clk_o         ( sample_clk_o       [12]    )
    // );

    assign ob_mem_cenb_o_tiles[12]  = '1;
    assign ob_mem_wenb_o_tiles[12]  = '1;
    assign ob_mem_addr_o_tiles[12]  = '0;
    assign ob_mem_data_o_tiles[12]  = '0;
    assign ib_mem_cenb_o_tiles[12]  = '1;
    assign ib_mem_wenb_o_tiles[12]  = '1;
    assign ib_mem_addr_o_tiles[12]  = '0;
    assign wb_mem_cenb_o_tiles[12]  = '1;
    assign wb_mem_wenb_o_tiles[12]  = '1;
    assign wb_mem_addr_o_tiles[12]  = '0;
    assign ps_mem_cenb_o_tiles[12]  = '1;
    assign ps_mem_wenb_o_tiles[12]  = '1;
    assign ps_mem_addr_o_tiles[12]  = '0;
    assign ps_mem_data_o_tiles[12]  = '0;
    assign ext_result_o_tiles [12]  = '0;
    assign ext_valid_o_tiles  [12]  = '0;
    assign done_o_tiles       [12]  = '0;

    // matrix_mult_wrapper_00 tile_13 (
    //   .clk_i                ( clk_i                     ),
    //   .rstn_async_i         ( rstn_async_i              ),
    //   .en_i                 ( tiles_clk_en       [13]    ),
    //   .start_i              ( start_i                   ),
    //   .test_config_i        ( test_config_i             ),
    //   .data_config_i        ( data_config_i             ),
    //   .ob_mem_cenb_o        ( ob_mem_cenb_o_tiles[13]    ),
    //   .ob_mem_wenb_o        ( ob_mem_wenb_o_tiles[13]    ),
    //   .ob_mem_addr_o        ( ob_mem_addr_o_tiles[13]    ),
    //   .ob_mem_data_o        ( ob_mem_data_o_tiles[13]    ),
    //   .ob_mem_data_i        ( ob_mem_data_i             ),
    //   .ib_mem_cenb_o        ( ib_mem_cenb_o_tiles[13]    ),
    //   .ib_mem_wenb_o        ( ib_mem_wenb_o_tiles[13]    ),
    //   .ib_mem_addr_o        ( ib_mem_addr_o_tiles[13]    ),
    //   .ib_mem_data_i        ( ib_mem_data_i             ),
    //   .wb_mem_cenb_o        ( wb_mem_cenb_o_tiles[13]    ),
    //   .wb_mem_wenb_o        ( wb_mem_wenb_o_tiles[13]    ),
    //   .wb_mem_addr_o        ( wb_mem_addr_o_tiles[13]    ),
    //   .wb_mem_data_i        ( wb_mem_data_i             ),
    //   .ps_mem_cenb_o        ( ps_mem_cenb_o_tiles[13]    ),
    //   .ps_mem_wenb_o        ( ps_mem_wenb_o_tiles[13]    ),
    //   .ps_mem_addr_o        ( ps_mem_addr_o_tiles[13]    ),
    //   .ps_mem_data_o        ( ps_mem_data_o_tiles[13]    ),
    //   .ps_mem_data_i        ( ps_mem_data_i             ),
    //   .ext_en_i             ( ext_en_i                  ),
    //   .ext_inputs_i         ( ext_inputs_i              ),
    //   .ext_result_o         ( ext_result_o_tiles [13]    ),
    //   .ext_valid_o          ( ext_valid_o_tiles  [13]    ),
    //   .done_o               ( done_o_tiles       [13]    )
    //   // .sample_clk_o         ( sample_clk_o       [13]    )
    // );

    assign ob_mem_cenb_o_tiles[13]  = '1;
    assign ob_mem_wenb_o_tiles[13]  = '1;
    assign ob_mem_addr_o_tiles[13]  = '0;
    assign ob_mem_data_o_tiles[13]  = '0;
    assign ib_mem_cenb_o_tiles[13]  = '1;
    assign ib_mem_wenb_o_tiles[13]  = '1;
    assign ib_mem_addr_o_tiles[13]  = '0;
    assign wb_mem_cenb_o_tiles[13]  = '1;
    assign wb_mem_wenb_o_tiles[13]  = '1;
    assign wb_mem_addr_o_tiles[13]  = '0;
    assign ps_mem_cenb_o_tiles[13]  = '1;
    assign ps_mem_wenb_o_tiles[13]  = '1;
    assign ps_mem_addr_o_tiles[13]  = '0;
    assign ps_mem_data_o_tiles[13]  = '0;
    assign ext_result_o_tiles [13]  = '0;
    assign ext_valid_o_tiles  [13]  = '0;
    assign done_o_tiles       [13]  = '0;

    // matrix_mult_wrapper_14 tile_14 (
    //   .clk_i                ( clk_i                     ),
    //   .rstn_async_i         ( rstn_async_i              ),
    //   .en_i                 ( tiles_clk_en       [14]    ),
    //   .start_i              ( start_i                   ),
    //   .test_config_i        ( test_config_i             ),
    //   .data_config_i        ( data_config_i             ),
    //   .ob_mem_cenb_o        ( ob_mem_cenb_o_tiles[14]    ),
    //   .ob_mem_wenb_o        ( ob_mem_wenb_o_tiles[14]    ),
    //   .ob_mem_addr_o        ( ob_mem_addr_o_tiles[14]    ),
    //   .ob_mem_data_o        ( ob_mem_data_o_tiles[14]    ),
    //   .ob_mem_data_i        ( ob_mem_data_i             ),
    //   .ib_mem_cenb_o        ( ib_mem_cenb_o_tiles[14]    ),
    //   .ib_mem_wenb_o        ( ib_mem_wenb_o_tiles[14]    ),
    //   .ib_mem_addr_o        ( ib_mem_addr_o_tiles[14]    ),
    //   .ib_mem_data_i        ( ib_mem_data_i             ),
    //   .wb_mem_cenb_o        ( wb_mem_cenb_o_tiles[14]    ),
    //   .wb_mem_wenb_o        ( wb_mem_wenb_o_tiles[14]    ),
    //   .wb_mem_addr_o        ( wb_mem_addr_o_tiles[14]    ),
    //   .wb_mem_data_i        ( wb_mem_data_i             ),
    //   // .ps_mem_cenb_o        ( ps_mem_cenb_o_tiles[14]    ),
    //   // .ps_mem_wenb_o        ( ps_mem_wenb_o_tiles[14]    ),
    //   // .ps_mem_addr_o        ( ps_mem_addr_o_tiles[14]    ),
    //   // .ps_mem_data_o        ( ps_mem_data_o_tiles[14]    ),
    //   // .ps_mem_data_i        ( ps_mem_data_i             ),
    //   .ext_en_i             ( ext_en_i                  ),
    //   .ext_inputs_i         ( ext_inputs_i              ),
    //   .ext_result_o         ( ext_result_o_tiles [14]    ),
    //   .ext_valid_o          ( ext_valid_o_tiles  [14]    ),
    //   .done_o               ( done_o_tiles       [14]    )
    //   // .sample_clk_o         ( sample_clk_o       [14]    )
    // );

    assign ob_mem_cenb_o_tiles[14]  = '1;
    assign ob_mem_wenb_o_tiles[14]  = '1;
    assign ob_mem_addr_o_tiles[14]  = '0;
    assign ob_mem_data_o_tiles[14]  = '0;
    assign ib_mem_cenb_o_tiles[14]  = '1;
    assign ib_mem_wenb_o_tiles[14]  = '1;
    assign ib_mem_addr_o_tiles[14]  = '0;
    assign wb_mem_cenb_o_tiles[14]  = '1;
    assign wb_mem_wenb_o_tiles[14]  = '1;
    assign wb_mem_addr_o_tiles[14]  = '0;
    assign ext_result_o_tiles [14]  = '0;
    assign ext_valid_o_tiles  [14]  = '0;
    assign done_o_tiles       [14]  = '0;


    always_ff @(posedge sample_clk_o[0]) begin
        dll_dummies_r[0] <= done_o_tiles[0];
    end

    always_ff @(posedge sample_clk_o[1]) begin
        dll_dummies_r[1] <= done_o_tiles[1];
    end

    always_ff @(posedge sample_clk_o[2]) begin
        dll_dummies_r[2] <= done_o_tiles[2];
    end

    always_ff @(posedge sample_clk_o[3]) begin
        dll_dummies_r[3] <= done_o_tiles[3];
    end

    always_ff @(posedge sample_clk_o[4]) begin
        dll_dummies_r[4] <= done_o_tiles[4];
    end

    always_ff @(posedge sample_clk_o[5]) begin
        dll_dummies_r[5] <= done_o_tiles[5];
    end

    always_ff @(posedge sample_clk_o[6]) begin
        dll_dummies_r[6] <= done_o_tiles[6];
    end

    always_ff @(posedge sample_clk_o[7]) begin
        dll_dummies_r[7] <= done_o_tiles[7];
    end

    always_ff @(posedge sample_clk_o[8]) begin
        dll_dummies_r[8] <= done_o_tiles[8];
    end

    always_ff @(posedge sample_clk_o[9]) begin
        dll_dummies_r[9] <= done_o_tiles[9];
    end

    always_ff @(posedge sample_clk_o[10]) begin
        dll_dummies_r[10] <= done_o_tiles[10];
    end

    always_ff @(posedge sample_clk_o[11]) begin
        dll_dummies_r[11] <= done_o_tiles[11];
    end

    always_ff @(posedge sample_clk_o[12]) begin
        dll_dummies_r[12] <= done_o_tiles[12];
    end

    always_ff @(posedge sample_clk_o[13]) begin
        dll_dummies_r[13] <= done_o_tiles[13];
    end

    always_ff @(posedge sample_clk_o[14]) begin
        dll_dummies_r[14] <= done_o_tiles[14];
    end

    // always_comb begin
    //   sample_clk_o <= {TILES_NUM{clk_i}};
    // end

    // CKBD3 CLK_BUFF_SAMPLE_0  ( .I(clk_i), .Z(sample_clk_o[0])  );
    // CKBD3 CLK_BUFF_SAMPLE_1  ( .I(clk_i), .Z(sample_clk_o[1])  );
    // CKBD3 CLK_BUFF_SAMPLE_2  ( .I(clk_i), .Z(sample_clk_o[2])  );
    // CKBD3 CLK_BUFF_SAMPLE_3  ( .I(clk_i), .Z(sample_clk_o[3])  );
    // CKBD3 CLK_BUFF_SAMPLE_4  ( .I(clk_i), .Z(sample_clk_o[4])  );
    // CKBD3 CLK_BUFF_SAMPLE_5  ( .I(clk_i), .Z(sample_clk_o[5])  );
    // CKBD3 CLK_BUFF_SAMPLE_6  ( .I(clk_i), .Z(sample_clk_o[6])  );
    // CKBD3 CLK_BUFF_SAMPLE_7  ( .I(clk_i), .Z(sample_clk_o[7])  );
    // CKBD3 CLK_BUFF_SAMPLE_8  ( .I(clk_i), .Z(sample_clk_o[8])  );
    // CKBD3 CLK_BUFF_SAMPLE_9  ( .I(clk_i), .Z(sample_clk_o[9])  );
    // CKBD3 CLK_BUFF_SAMPLE_10 ( .I(clk_i), .Z(sample_clk_o[10]) );
    // CKBD3 CLK_BUFF_SAMPLE_11 ( .I(clk_i), .Z(sample_clk_o[11]) );
    // CKBD3 CLK_BUFF_SAMPLE_12 ( .I(clk_i), .Z(sample_clk_o[12]) );
    // CKBD3 CLK_BUFF_SAMPLE_13 ( .I(clk_i), .Z(sample_clk_o[13]) );
    // CKBD3 CLK_BUFF_SAMPLE_14 ( .I(clk_i), .Z(sample_clk_o[14]) );

    assign sample_clk_o[0]  = clk_i;
    assign sample_clk_o[1]  = clk_i;
    assign sample_clk_o[2]  = clk_i;
    assign sample_clk_o[3]  = clk_i;
    assign sample_clk_o[4]  = clk_i;
    assign sample_clk_o[5]  = clk_i;
    assign sample_clk_o[6]  = clk_i;
    assign sample_clk_o[7]  = clk_i;
    assign sample_clk_o[8]  = clk_i;
    assign sample_clk_o[9]  = clk_i;
    assign sample_clk_o[10] = clk_i;
    assign sample_clk_o[11] = clk_i;
    assign sample_clk_o[12] = clk_i;
    assign sample_clk_o[13] = clk_i;
    assign sample_clk_o[14] = clk_i;

    // These block do not use PSUM memory
    assign ps_mem_cenb_o_tiles[1]    = '1;
    assign ps_mem_wenb_o_tiles[1]    = '1;
    assign ps_mem_addr_o_tiles[1]    = '0;
    assign ps_mem_data_o_tiles[1]    = '0;

    assign ps_mem_cenb_o_tiles[2]    = '1;
    assign ps_mem_wenb_o_tiles[2]    = '1;
    assign ps_mem_addr_o_tiles[2]    = '0;
    assign ps_mem_data_o_tiles[2]    = '0;

    assign ps_mem_cenb_o_tiles[3]    = '1;
    assign ps_mem_wenb_o_tiles[3]    = '1;
    assign ps_mem_addr_o_tiles[3]    = '0;
    assign ps_mem_data_o_tiles[3]    = '0;

    assign ps_mem_cenb_o_tiles[5]    = '1;
    assign ps_mem_wenb_o_tiles[5]    = '1;
    assign ps_mem_addr_o_tiles[5]    = '0;
    assign ps_mem_data_o_tiles[5]    = '0;

    assign ps_mem_cenb_o_tiles[6]    = '1;
    assign ps_mem_wenb_o_tiles[6]    = '1;
    assign ps_mem_addr_o_tiles[6]    = '0;
    assign ps_mem_data_o_tiles[6]    = '0;

    assign ps_mem_cenb_o_tiles[7]    = '1;
    assign ps_mem_wenb_o_tiles[7]    = '1;
    assign ps_mem_addr_o_tiles[7]    = '0;
    assign ps_mem_data_o_tiles[7]    = '0;

    assign ps_mem_cenb_o_tiles[8]    = '1;
    assign ps_mem_wenb_o_tiles[8]    = '1;
    assign ps_mem_addr_o_tiles[8]    = '0;
    assign ps_mem_data_o_tiles[8]    = '0;

    assign ps_mem_cenb_o_tiles[9]    = '1;
    assign ps_mem_wenb_o_tiles[9]    = '1;
    assign ps_mem_addr_o_tiles[9]    = '0;
    assign ps_mem_data_o_tiles[9]    = '0;

    assign ps_mem_cenb_o_tiles[10]   = '1;
    assign ps_mem_wenb_o_tiles[10]   = '1;
    assign ps_mem_addr_o_tiles[10]   = '0;
    assign ps_mem_data_o_tiles[10]   = '0;

    assign ps_mem_cenb_o_tiles[11]   = '1;
    assign ps_mem_wenb_o_tiles[11]   = '1;
    assign ps_mem_addr_o_tiles[11]   = '0;
    assign ps_mem_data_o_tiles[11]   = '0;

    assign ps_mem_cenb_o_tiles[14]   = '1;
    assign ps_mem_wenb_o_tiles[14]   = '1;
    assign ps_mem_addr_o_tiles[14]   = '0;
    assign ps_mem_data_o_tiles[14]   = '0;

    // always_comb begin
    //   ob_mem_cenb_o   = ob_mem_cenb_o_tiles [tiles_block_sel];
    //   ob_mem_wenb_o   = ob_mem_wenb_o_tiles [tiles_block_sel];
    //   ob_mem_addr_o   = ob_mem_addr_o_tiles [tiles_block_sel];
    //   ob_mem_data_o   = ob_mem_data_o_tiles [tiles_block_sel];
    //   ps_mem_cenb_o   = ps_mem_cenb_o_tiles [tiles_block_sel];
    //   ps_mem_wenb_o   = ps_mem_wenb_o_tiles [tiles_block_sel];
    //   ps_mem_addr_o   = ps_mem_addr_o_tiles [tiles_block_sel];
    //   ps_mem_data_o   = ps_mem_data_o_tiles [tiles_block_sel];
    //   wb_mem_cenb_o   = wb_mem_cenb_o_tiles [tiles_block_sel];
    //   wb_mem_wenb_o   = wb_mem_wenb_o_tiles [tiles_block_sel];
    //   wb_mem_addr_o   = wb_mem_addr_o_tiles [tiles_block_sel];
    //   ib_mem_cenb_o   = ib_mem_cenb_o_tiles [tiles_block_sel];
    //   ib_mem_wenb_o   = ib_mem_wenb_o_tiles [tiles_block_sel];
    //   ib_mem_addr_o   = ib_mem_addr_o_tiles [tiles_block_sel];
    //   ext_result_o    = ext_result_o_tiles  [tiles_block_sel];
    //   ext_valid_o     = ext_valid_o_tiles   [tiles_block_sel];
    //   done_o          = done_o_tiles        [tiles_block_sel];
    //   dll_dummy_o     = dll_dummies_r       [tiles_block_sel];
    // end

    always_comb begin
        unique case (tiles_block_sel)
            4'd0: begin
                ob_mem_cenb_o   = ob_mem_cenb_o_tiles [0];
                ob_mem_wenb_o   = ob_mem_wenb_o_tiles [0];
                ob_mem_addr_o   = ob_mem_addr_o_tiles [0];
                ob_mem_data_o   = ob_mem_data_o_tiles [0];
                ps_mem_cenb_o   = ps_mem_cenb_o_tiles [0];
                ps_mem_wenb_o   = ps_mem_wenb_o_tiles [0];
                ps_mem_addr_o   = ps_mem_addr_o_tiles [0];
                ps_mem_data_o   = ps_mem_data_o_tiles [0];
                wb_mem_cenb_o   = wb_mem_cenb_o_tiles [0];
                wb_mem_wenb_o   = wb_mem_wenb_o_tiles [0];
                wb_mem_addr_o   = wb_mem_addr_o_tiles [0];
                ib_mem_cenb_o   = ib_mem_cenb_o_tiles [0];
                ib_mem_wenb_o   = ib_mem_wenb_o_tiles [0];
                ib_mem_addr_o   = ib_mem_addr_o_tiles [0];
                ext_result_o    = ext_result_o_tiles  [0];
                ext_valid_o     = ext_valid_o_tiles   [0];
                done_o          = done_o_tiles        [0];
                dll_dummy_o     = dll_dummies_r       [0];
            end
            4'd1: begin
                ob_mem_cenb_o   = ob_mem_cenb_o_tiles [1];
                ob_mem_wenb_o   = ob_mem_wenb_o_tiles [1];
                ob_mem_addr_o   = ob_mem_addr_o_tiles [1];
                ob_mem_data_o   = ob_mem_data_o_tiles [1];
                ps_mem_cenb_o   = ps_mem_cenb_o_tiles [1];
                ps_mem_wenb_o   = ps_mem_wenb_o_tiles [1];
                ps_mem_addr_o   = ps_mem_addr_o_tiles [1];
                ps_mem_data_o   = ps_mem_data_o_tiles [1];
                wb_mem_cenb_o   = wb_mem_cenb_o_tiles [1];
                wb_mem_wenb_o   = wb_mem_wenb_o_tiles [1];
                wb_mem_addr_o   = wb_mem_addr_o_tiles [1];
                ib_mem_cenb_o   = ib_mem_cenb_o_tiles [1];
                ib_mem_wenb_o   = ib_mem_wenb_o_tiles [1];
                ib_mem_addr_o   = ib_mem_addr_o_tiles [1];
                ext_result_o    = ext_result_o_tiles  [1];
                ext_valid_o     = ext_valid_o_tiles   [1];
                done_o          = done_o_tiles        [1];
                dll_dummy_o     = dll_dummies_r       [1];
            end
            4'd2: begin
                ob_mem_cenb_o   = ob_mem_cenb_o_tiles [2];
                ob_mem_wenb_o   = ob_mem_wenb_o_tiles [2];
                ob_mem_addr_o   = ob_mem_addr_o_tiles [2];
                ob_mem_data_o   = ob_mem_data_o_tiles [2];
                ps_mem_cenb_o   = ps_mem_cenb_o_tiles [2];
                ps_mem_wenb_o   = ps_mem_wenb_o_tiles [2];
                ps_mem_addr_o   = ps_mem_addr_o_tiles [2];
                ps_mem_data_o   = ps_mem_data_o_tiles [2];
                wb_mem_cenb_o   = wb_mem_cenb_o_tiles [2];
                wb_mem_wenb_o   = wb_mem_wenb_o_tiles [2];
                wb_mem_addr_o   = wb_mem_addr_o_tiles [2];
                ib_mem_cenb_o   = ib_mem_cenb_o_tiles [2];
                ib_mem_wenb_o   = ib_mem_wenb_o_tiles [2];
                ib_mem_addr_o   = ib_mem_addr_o_tiles [2];
                ext_result_o    = ext_result_o_tiles  [2];
                ext_valid_o     = ext_valid_o_tiles   [2];
                done_o          = done_o_tiles        [2];
                dll_dummy_o     = dll_dummies_r       [2];
            end
            4'd3: begin
                ob_mem_cenb_o   = ob_mem_cenb_o_tiles [3];
                ob_mem_wenb_o   = ob_mem_wenb_o_tiles [3];
                ob_mem_addr_o   = ob_mem_addr_o_tiles [3];
                ob_mem_data_o   = ob_mem_data_o_tiles [3];
                ps_mem_cenb_o   = ps_mem_cenb_o_tiles [3];
                ps_mem_wenb_o   = ps_mem_wenb_o_tiles [3];
                ps_mem_addr_o   = ps_mem_addr_o_tiles [3];
                ps_mem_data_o   = ps_mem_data_o_tiles [3];
                wb_mem_cenb_o   = wb_mem_cenb_o_tiles [3];
                wb_mem_wenb_o   = wb_mem_wenb_o_tiles [3];
                wb_mem_addr_o   = wb_mem_addr_o_tiles [3];
                ib_mem_cenb_o   = ib_mem_cenb_o_tiles [3];
                ib_mem_wenb_o   = ib_mem_wenb_o_tiles [3];
                ib_mem_addr_o   = ib_mem_addr_o_tiles [3];
                ext_result_o    = ext_result_o_tiles  [3];
                ext_valid_o     = ext_valid_o_tiles   [3];
                done_o          = done_o_tiles        [3];
                dll_dummy_o     = dll_dummies_r       [3];
            end
            4'd4: begin
                ob_mem_cenb_o   = ob_mem_cenb_o_tiles [4];
                ob_mem_wenb_o   = ob_mem_wenb_o_tiles [4];
                ob_mem_addr_o   = ob_mem_addr_o_tiles [4];
                ob_mem_data_o   = ob_mem_data_o_tiles [4];
                ps_mem_cenb_o   = ps_mem_cenb_o_tiles [4];
                ps_mem_wenb_o   = ps_mem_wenb_o_tiles [4];
                ps_mem_addr_o   = ps_mem_addr_o_tiles [4];
                ps_mem_data_o   = ps_mem_data_o_tiles [4];
                wb_mem_cenb_o   = wb_mem_cenb_o_tiles [4];
                wb_mem_wenb_o   = wb_mem_wenb_o_tiles [4];
                wb_mem_addr_o   = wb_mem_addr_o_tiles [4];
                ib_mem_cenb_o   = ib_mem_cenb_o_tiles [4];
                ib_mem_wenb_o   = ib_mem_wenb_o_tiles [4];
                ib_mem_addr_o   = ib_mem_addr_o_tiles [4];
                ext_result_o    = ext_result_o_tiles  [4];
                ext_valid_o     = ext_valid_o_tiles   [4];
                done_o          = done_o_tiles        [4];
                dll_dummy_o     = dll_dummies_r       [4];
            end
            4'd5: begin
                ob_mem_cenb_o   = ob_mem_cenb_o_tiles [5];
                ob_mem_wenb_o   = ob_mem_wenb_o_tiles [5];
                ob_mem_addr_o   = ob_mem_addr_o_tiles [5];
                ob_mem_data_o   = ob_mem_data_o_tiles [5];
                ps_mem_cenb_o   = ps_mem_cenb_o_tiles [5];
                ps_mem_wenb_o   = ps_mem_wenb_o_tiles [5];
                ps_mem_addr_o   = ps_mem_addr_o_tiles [5];
                ps_mem_data_o   = ps_mem_data_o_tiles [5];
                wb_mem_cenb_o   = wb_mem_cenb_o_tiles [5];
                wb_mem_wenb_o   = wb_mem_wenb_o_tiles [5];
                wb_mem_addr_o   = wb_mem_addr_o_tiles [5];
                ib_mem_cenb_o   = ib_mem_cenb_o_tiles [5];
                ib_mem_wenb_o   = ib_mem_wenb_o_tiles [5];
                ib_mem_addr_o   = ib_mem_addr_o_tiles [5];
                ext_result_o    = ext_result_o_tiles  [5];
                ext_valid_o     = ext_valid_o_tiles   [5];
                done_o          = done_o_tiles        [5];
                dll_dummy_o     = dll_dummies_r       [5];
            end
            4'd6: begin
                ob_mem_cenb_o   = ob_mem_cenb_o_tiles [6];
                ob_mem_wenb_o   = ob_mem_wenb_o_tiles [6];
                ob_mem_addr_o   = ob_mem_addr_o_tiles [6];
                ob_mem_data_o   = ob_mem_data_o_tiles [6];
                ps_mem_cenb_o   = ps_mem_cenb_o_tiles [6];
                ps_mem_wenb_o   = ps_mem_wenb_o_tiles [6];
                ps_mem_addr_o   = ps_mem_addr_o_tiles [6];
                ps_mem_data_o   = ps_mem_data_o_tiles [6];
                wb_mem_cenb_o   = wb_mem_cenb_o_tiles [6];
                wb_mem_wenb_o   = wb_mem_wenb_o_tiles [6];
                wb_mem_addr_o   = wb_mem_addr_o_tiles [6];
                ib_mem_cenb_o   = ib_mem_cenb_o_tiles [6];
                ib_mem_wenb_o   = ib_mem_wenb_o_tiles [6];
                ib_mem_addr_o   = ib_mem_addr_o_tiles [6];
                ext_result_o    = ext_result_o_tiles  [6];
                ext_valid_o     = ext_valid_o_tiles   [6];
                done_o          = done_o_tiles        [6];
                dll_dummy_o     = dll_dummies_r       [6];
            end
            4'd7: begin
                ob_mem_cenb_o   = ob_mem_cenb_o_tiles [7];
                ob_mem_wenb_o   = ob_mem_wenb_o_tiles [7];
                ob_mem_addr_o   = ob_mem_addr_o_tiles [7];
                ob_mem_data_o   = ob_mem_data_o_tiles [7];
                ps_mem_cenb_o   = ps_mem_cenb_o_tiles [7];
                ps_mem_wenb_o   = ps_mem_wenb_o_tiles [7];
                ps_mem_addr_o   = ps_mem_addr_o_tiles [7];
                ps_mem_data_o   = ps_mem_data_o_tiles [7];
                wb_mem_cenb_o   = wb_mem_cenb_o_tiles [7];
                wb_mem_wenb_o   = wb_mem_wenb_o_tiles [7];
                wb_mem_addr_o   = wb_mem_addr_o_tiles [7];
                ib_mem_cenb_o   = ib_mem_cenb_o_tiles [7];
                ib_mem_wenb_o   = ib_mem_wenb_o_tiles [7];
                ib_mem_addr_o   = ib_mem_addr_o_tiles [7];
                ext_result_o    = ext_result_o_tiles  [7];
                ext_valid_o     = ext_valid_o_tiles   [7];
                done_o          = done_o_tiles        [7];
                dll_dummy_o     = dll_dummies_r       [7];
            end
            4'd8: begin
                ob_mem_cenb_o   = ob_mem_cenb_o_tiles [8];
                ob_mem_wenb_o   = ob_mem_wenb_o_tiles [8];
                ob_mem_addr_o   = ob_mem_addr_o_tiles [8];
                ob_mem_data_o   = ob_mem_data_o_tiles [8];
                ps_mem_cenb_o   = ps_mem_cenb_o_tiles [8];
                ps_mem_wenb_o   = ps_mem_wenb_o_tiles [8];
                ps_mem_addr_o   = ps_mem_addr_o_tiles [8];
                ps_mem_data_o   = ps_mem_data_o_tiles [8];
                wb_mem_cenb_o   = wb_mem_cenb_o_tiles [8];
                wb_mem_wenb_o   = wb_mem_wenb_o_tiles [8];
                wb_mem_addr_o   = wb_mem_addr_o_tiles [8];
                ib_mem_cenb_o   = ib_mem_cenb_o_tiles [8];
                ib_mem_wenb_o   = ib_mem_wenb_o_tiles [8];
                ib_mem_addr_o   = ib_mem_addr_o_tiles [8];
                ext_result_o    = ext_result_o_tiles  [8];
                ext_valid_o     = ext_valid_o_tiles   [8];
                done_o          = done_o_tiles        [8];
                dll_dummy_o     = dll_dummies_r       [8];
            end
            4'd9: begin
                ob_mem_cenb_o   = ob_mem_cenb_o_tiles [9];
                ob_mem_wenb_o   = ob_mem_wenb_o_tiles [9];
                ob_mem_addr_o   = ob_mem_addr_o_tiles [9];
                ob_mem_data_o   = ob_mem_data_o_tiles [9];
                ps_mem_cenb_o   = ps_mem_cenb_o_tiles [9];
                ps_mem_wenb_o   = ps_mem_wenb_o_tiles [9];
                ps_mem_addr_o   = ps_mem_addr_o_tiles [9];
                ps_mem_data_o   = ps_mem_data_o_tiles [9];
                wb_mem_cenb_o   = wb_mem_cenb_o_tiles [9];
                wb_mem_wenb_o   = wb_mem_wenb_o_tiles [9];
                wb_mem_addr_o   = wb_mem_addr_o_tiles [9];
                ib_mem_cenb_o   = ib_mem_cenb_o_tiles [9];
                ib_mem_wenb_o   = ib_mem_wenb_o_tiles [9];
                ib_mem_addr_o   = ib_mem_addr_o_tiles [9];
                ext_result_o    = ext_result_o_tiles  [9];
                ext_valid_o     = ext_valid_o_tiles   [9];
                done_o          = done_o_tiles        [9];
                dll_dummy_o     = dll_dummies_r       [9];
            end
            4'd10: begin
                ob_mem_cenb_o   = ob_mem_cenb_o_tiles [10];
                ob_mem_wenb_o   = ob_mem_wenb_o_tiles [10];
                ob_mem_addr_o   = ob_mem_addr_o_tiles [10];
                ob_mem_data_o   = ob_mem_data_o_tiles [10];
                ps_mem_cenb_o   = ps_mem_cenb_o_tiles [10];
                ps_mem_wenb_o   = ps_mem_wenb_o_tiles [10];
                ps_mem_addr_o   = ps_mem_addr_o_tiles [10];
                ps_mem_data_o   = ps_mem_data_o_tiles [10];
                wb_mem_cenb_o   = wb_mem_cenb_o_tiles [10];
                wb_mem_wenb_o   = wb_mem_wenb_o_tiles [10];
                wb_mem_addr_o   = wb_mem_addr_o_tiles [10];
                ib_mem_cenb_o   = ib_mem_cenb_o_tiles [10];
                ib_mem_wenb_o   = ib_mem_wenb_o_tiles [10];
                ib_mem_addr_o   = ib_mem_addr_o_tiles [10];
                ext_result_o    = ext_result_o_tiles  [10];
                ext_valid_o     = ext_valid_o_tiles   [10];
                done_o          = done_o_tiles        [10];
                dll_dummy_o     = dll_dummies_r       [10];
            end
            4'd11: begin
                ob_mem_cenb_o   = ob_mem_cenb_o_tiles [11];
                ob_mem_wenb_o   = ob_mem_wenb_o_tiles [11];
                ob_mem_addr_o   = ob_mem_addr_o_tiles [11];
                ob_mem_data_o   = ob_mem_data_o_tiles [11];
                ps_mem_cenb_o   = ps_mem_cenb_o_tiles [11];
                ps_mem_wenb_o   = ps_mem_wenb_o_tiles [11];
                ps_mem_addr_o   = ps_mem_addr_o_tiles [11];
                ps_mem_data_o   = ps_mem_data_o_tiles [11];
                wb_mem_cenb_o   = wb_mem_cenb_o_tiles [11];
                wb_mem_wenb_o   = wb_mem_wenb_o_tiles [11];
                wb_mem_addr_o   = wb_mem_addr_o_tiles [11];
                ib_mem_cenb_o   = ib_mem_cenb_o_tiles [11];
                ib_mem_wenb_o   = ib_mem_wenb_o_tiles [11];
                ib_mem_addr_o   = ib_mem_addr_o_tiles [11];
                ext_result_o    = ext_result_o_tiles  [11];
                ext_valid_o     = ext_valid_o_tiles   [11];
                done_o          = done_o_tiles        [11];
                dll_dummy_o     = dll_dummies_r       [11];
            end
            4'd12: begin
                ob_mem_cenb_o   = ob_mem_cenb_o_tiles [12];
                ob_mem_wenb_o   = ob_mem_wenb_o_tiles [12];
                ob_mem_addr_o   = ob_mem_addr_o_tiles [12];
                ob_mem_data_o   = ob_mem_data_o_tiles [12];
                ps_mem_cenb_o   = ps_mem_cenb_o_tiles [12];
                ps_mem_wenb_o   = ps_mem_wenb_o_tiles [12];
                ps_mem_addr_o   = ps_mem_addr_o_tiles [12];
                ps_mem_data_o   = ps_mem_data_o_tiles [12];
                wb_mem_cenb_o   = wb_mem_cenb_o_tiles [12];
                wb_mem_wenb_o   = wb_mem_wenb_o_tiles [12];
                wb_mem_addr_o   = wb_mem_addr_o_tiles [12];
                ib_mem_cenb_o   = ib_mem_cenb_o_tiles [12];
                ib_mem_wenb_o   = ib_mem_wenb_o_tiles [12];
                ib_mem_addr_o   = ib_mem_addr_o_tiles [12];
                ext_result_o    = ext_result_o_tiles  [12];
                ext_valid_o     = ext_valid_o_tiles   [12];
                done_o          = done_o_tiles        [12];
                dll_dummy_o     = dll_dummies_r       [12];
            end
            4'd13: begin
                ob_mem_cenb_o   = ob_mem_cenb_o_tiles [13];
                ob_mem_wenb_o   = ob_mem_wenb_o_tiles [13];
                ob_mem_addr_o   = ob_mem_addr_o_tiles [13];
                ob_mem_data_o   = ob_mem_data_o_tiles [13];
                ps_mem_cenb_o   = ps_mem_cenb_o_tiles [13];
                ps_mem_wenb_o   = ps_mem_wenb_o_tiles [13];
                ps_mem_addr_o   = ps_mem_addr_o_tiles [13];
                ps_mem_data_o   = ps_mem_data_o_tiles [13];
                wb_mem_cenb_o   = wb_mem_cenb_o_tiles [13];
                wb_mem_wenb_o   = wb_mem_wenb_o_tiles [13];
                wb_mem_addr_o   = wb_mem_addr_o_tiles [13];
                ib_mem_cenb_o   = ib_mem_cenb_o_tiles [13];
                ib_mem_wenb_o   = ib_mem_wenb_o_tiles [13];
                ib_mem_addr_o   = ib_mem_addr_o_tiles [13];
                ext_result_o    = ext_result_o_tiles  [13];
                ext_valid_o     = ext_valid_o_tiles   [13];
                done_o          = done_o_tiles        [13];
                dll_dummy_o     = dll_dummies_r       [13];
            end
            4'd14: begin
                ob_mem_cenb_o   = ob_mem_cenb_o_tiles [14];
                ob_mem_wenb_o   = ob_mem_wenb_o_tiles [14];
                ob_mem_addr_o   = ob_mem_addr_o_tiles [14];
                ob_mem_data_o   = ob_mem_data_o_tiles [14];
                ps_mem_cenb_o   = ps_mem_cenb_o_tiles [14];
                ps_mem_wenb_o   = ps_mem_wenb_o_tiles [14];
                ps_mem_addr_o   = ps_mem_addr_o_tiles [14];
                ps_mem_data_o   = ps_mem_data_o_tiles [14];
                wb_mem_cenb_o   = wb_mem_cenb_o_tiles [14];
                wb_mem_wenb_o   = wb_mem_wenb_o_tiles [14];
                wb_mem_addr_o   = wb_mem_addr_o_tiles [14];
                ib_mem_cenb_o   = ib_mem_cenb_o_tiles [14];
                ib_mem_wenb_o   = ib_mem_wenb_o_tiles [14];
                ib_mem_addr_o   = ib_mem_addr_o_tiles [14];
                ext_result_o    = ext_result_o_tiles  [14];
                ext_valid_o     = ext_valid_o_tiles   [14];
                done_o          = done_o_tiles        [14];
                dll_dummy_o     = dll_dummies_r       [14];
            end
            default: begin
                ob_mem_cenb_o   = '1;
                ob_mem_wenb_o   = '1;
                ob_mem_addr_o   = '0;
                ob_mem_data_o   = '0;
                ps_mem_cenb_o   = '1;
                ps_mem_wenb_o   = '1;
                ps_mem_addr_o   = '0;
                ps_mem_data_o   = '0;
                wb_mem_cenb_o   = '1;
                wb_mem_wenb_o   = '1;
                wb_mem_addr_o   = '0;
                ib_mem_cenb_o   = '1;
                ib_mem_wenb_o   = '1;
                ib_mem_addr_o   = '0;
                ext_result_o    = '0;
                ext_valid_o     = '0;
                done_o          = '0;
                dll_dummy_o     = '0;
            end
        endcase
    end

    assign tiles_clk_en_o = tiles_clk_en;

endmodule
