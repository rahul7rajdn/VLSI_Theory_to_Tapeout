// This is auto-generated file from the Scan Chain Compiler.
module scan_module
(
    input 	 scan_in,
    input 	 update,
    input 	 capture,
    input 	 phi,
    input 	 phi_bar,
    output 	 scan_out,
    output [3:0] scan_clk_sel,
    output [3:0] scan_clk_out_sel,
    output scan_clk_out_en,
    output scan_ro0_en,
    output [3:0] scan_ro0_s,
    output [1:0] scan_ro0_fine,
    output scan_ro1_en,
    output [3:0] scan_ro1_s,
    output [1:0] scan_ro1_fine,
    output scan_ro0_syn_en,
    output [3:0] scan_ro0_syn_fine,
    output [2:0] scan_ro0_syn_div,
    output scan_ro1_syn_en,
    output [3:0] scan_ro1_syn_fine,
    output [2:0] scan_ro1_syn_div,
    output [1:0] scan_clk_sel_syn,
    output scan_test_wb_sel,
    output [31:0] scan_wb_data_o,
    output [31:0] scan_wb_addr_i,
    output scan_wb_we,
    input [31:0] scan_wb_data_i,
    output ext_ib_cenb_o,
    output ext_ib_wenb_o,
    output [8:0] ext_ib_addr_o,
    output [55:0] ext_ib_data_o,
    input [55:0] ext_ib_data_i,
    output ext_wb_cenb_o,
    output ext_wb_wenb_o,
    output [8:0] ext_wb_addr_o,
    output [55:0] ext_wb_data_o,
    input [55:0] ext_wb_data_i,
    output ext_ob_cenb_o,
    output ext_ob_wenb_o,
    output [8:0] ext_ob_addr_o,
    output [55:0] ext_ob_data_o,
    input [55:0] ext_ob_data_i,
    output ext_ps_cenb_o,
    output ext_ps_wenb_o,
    output [8:0] ext_ps_addr_o,
    output [55:0] ext_ps_data_o,
    input [55:0] ext_ps_data_i,
    output [3:0] scan_tiles_block_sel,
    output scan_tiles_clk_en,
    output tiles_start_i,
    output tiles_ext_en_i,
    output [69:0] tiles_test_config_i,
    output [57:0] tiles_data_config_i,
    output [97:0] tiles_ext_inputs_i,
    input [63:0] tiles_ext_result_o,
    input tiles_ext_valid_o,
    input tiles_done_o,
    output dll0_closed_loop_en,
    output [59:0] dll0_open_loop_ctl,
    output dll0_cpol_ctl,
    output dll0_bypass,
    output dll0_sample_bypass_i,
    output [4:0] dll0_sample_ctl_i,
    input [59:0] dll0_scan_register,
    input dll0_stable,
    input dll0_lagging,
    input dll0_leading,
    input dll0_scan_cpol,
    output dll0_scan_cpol_bypass,
    output tile_to_mem_en,
    output cpu_ctl_en,
    output [31:0] mem_cpu_unused_i_WENA,
    output [31:0] mem_cpu_unused_i_DA,
    output [2:0] mem_cpu_unused_i_EMAA,
    output [2:0] mem_cpu_unused_i_EMAB,
    output mem_cpu_unused_i_TENA,
    output mem_cpu_unused_i_BENA,
    output mem_cpu_unused_i_TCENA,
    output [31:0] mem_cpu_unused_i_TWENA,
    output [11:0] mem_cpu_unused_i_TAA,
    output [31:0] mem_cpu_unused_i_TDA,
    output [31:0] mem_cpu_unused_i_TQA,
    output mem_cpu_unused_i_TENB,
    output mem_cpu_unused_i_BENB,
    output mem_cpu_unused_i_TCENB,
    output [31:0] mem_cpu_unused_i_TWENB,
    output [11:0] mem_cpu_unused_i_TAB,
    output [31:0] mem_cpu_unused_i_TDB,
    output [31:0] mem_cpu_unused_i_TQB,
    output mem_cpu_unused_i_GWENA,
    output mem_cpu_unused_i_TGWENA,
    output mem_cpu_unused_i_TGWENB,
    output mem_cpu_unused_i_RETN,
    input mem_cpu_unused_o_CENYA,
    input [31:0] mem_cpu_unused_o_WENYA,
    input [11:0] mem_cpu_unused_o_AYA,
    input [31:0] mem_cpu_unused_o_DYA,
    input mem_cpu_unused_o_CENYB,
    input [31:0] mem_cpu_unused_o_WENYB,
    input [11:0] mem_cpu_unused_o_AYB,
    input [31:0] mem_cpu_unused_o_DYB,
    input mem_cpu_unused_o_GWENYA,
    input mem_cpu_unused_o_GWENYB,
    output [256:0] mem_ib_unused_i_o,
    input [133:0] mem_ib_unused_o_i,
    output [256:0] mem_wb_unused_i_o,
    input [133:0] mem_wb_unused_o_i,
    output [256:0] mem_ob_unused_i_o,
    input [133:0] mem_ob_unused_o_i,
    output [256:0] mem_ps_unused_i_o,
    input [133:0] mem_ps_unused_o_i,
    input mem_dummy_dll
);
    wire [3082:0] scan_cell_out;
    wire [3082:0] chip_data_out;
    wire [3082:0] chip_data_in;

    scan_cell sc[3082:0] (
		       .scan_in({scan_in,scan_cell_out[3082:1]}),
		       .scan_out(scan_cell_out[3082:0]),
		       .phi(phi),
		       .phi_bar(phi_bar),
		       .capture(capture),
		       .update(update),
		       .chip_data_out(chip_data_out),
		       .chip_data_in(chip_data_in)
    );
    assign scan_out = scan_cell_out[0];
    //Autogen all these assignments.
    //Make assignments for chip_data_in
    assign scan_clk_sel = chip_data_in[3:0];
    assign scan_clk_out_sel = chip_data_in[7:4];
    assign scan_clk_out_en = chip_data_in[8:8];
    assign scan_ro0_en = chip_data_in[9:9];
    assign scan_ro0_s = chip_data_in[13:10];
    assign scan_ro0_fine = chip_data_in[15:14];
    assign scan_ro1_en = chip_data_in[16:16];
    assign scan_ro1_s = chip_data_in[20:17];
    assign scan_ro1_fine = chip_data_in[22:21];
    assign scan_ro0_syn_en = chip_data_in[23:23];
    assign scan_ro0_syn_fine = chip_data_in[27:24];
    assign scan_ro0_syn_div = chip_data_in[30:28];
    assign scan_ro1_syn_en = chip_data_in[31:31];
    assign scan_ro1_syn_fine = chip_data_in[35:32];
    assign scan_ro1_syn_div = chip_data_in[38:36];
    assign scan_clk_sel_syn = chip_data_in[40:39];
    assign scan_test_wb_sel = chip_data_in[41:41];
    assign scan_wb_data_o = chip_data_in[73:42];
    assign scan_wb_addr_i = chip_data_in[105:74];
    assign scan_wb_we = chip_data_in[106:106];
    assign ext_ib_cenb_o = chip_data_in[139:139];
    assign ext_ib_wenb_o = chip_data_in[140:140];
    assign ext_ib_addr_o = chip_data_in[149:141];
    assign ext_ib_data_o = chip_data_in[205:150];
    assign ext_wb_cenb_o = chip_data_in[262:262];
    assign ext_wb_wenb_o = chip_data_in[263:263];
    assign ext_wb_addr_o = chip_data_in[272:264];
    assign ext_wb_data_o = chip_data_in[328:273];
    assign ext_ob_cenb_o = chip_data_in[385:385];
    assign ext_ob_wenb_o = chip_data_in[386:386];
    assign ext_ob_addr_o = chip_data_in[395:387];
    assign ext_ob_data_o = chip_data_in[451:396];
    assign ext_ps_cenb_o = chip_data_in[508:508];
    assign ext_ps_wenb_o = chip_data_in[509:509];
    assign ext_ps_addr_o = chip_data_in[518:510];
    assign ext_ps_data_o = chip_data_in[574:519];
    assign scan_tiles_block_sel = chip_data_in[634:631];
    assign scan_tiles_clk_en = chip_data_in[635:635];
    assign tiles_start_i = chip_data_in[636:636];
    assign tiles_ext_en_i = chip_data_in[637:637];
    assign tiles_test_config_i = chip_data_in[707:638];
    assign tiles_data_config_i = chip_data_in[765:708];
    assign tiles_ext_inputs_i = chip_data_in[863:766];
    assign dll0_closed_loop_en = chip_data_in[930:930];
    assign dll0_open_loop_ctl = chip_data_in[990:931];
    assign dll0_cpol_ctl = chip_data_in[991:991];
    assign dll0_bypass = chip_data_in[992:992];
    assign dll0_sample_bypass_i = chip_data_in[993:993];
    assign dll0_sample_ctl_i = chip_data_in[998:994];
    assign dll0_scan_cpol_bypass = chip_data_in[1063:1063];
    assign tile_to_mem_en = chip_data_in[1064:1064];
    assign cpu_ctl_en = chip_data_in[1065:1065];
    assign mem_cpu_unused_i_WENA = chip_data_in[1097:1066];
    assign mem_cpu_unused_i_DA = chip_data_in[1129:1098];
    assign mem_cpu_unused_i_EMAA = chip_data_in[1132:1130];
    assign mem_cpu_unused_i_EMAB = chip_data_in[1135:1133];
    assign mem_cpu_unused_i_TENA = chip_data_in[1136:1136];
    assign mem_cpu_unused_i_BENA = chip_data_in[1137:1137];
    assign mem_cpu_unused_i_TCENA = chip_data_in[1138:1138];
    assign mem_cpu_unused_i_TWENA = chip_data_in[1170:1139];
    assign mem_cpu_unused_i_TAA = chip_data_in[1182:1171];
    assign mem_cpu_unused_i_TDA = chip_data_in[1214:1183];
    assign mem_cpu_unused_i_TQA = chip_data_in[1246:1215];
    assign mem_cpu_unused_i_TENB = chip_data_in[1247:1247];
    assign mem_cpu_unused_i_BENB = chip_data_in[1248:1248];
    assign mem_cpu_unused_i_TCENB = chip_data_in[1249:1249];
    assign mem_cpu_unused_i_TWENB = chip_data_in[1281:1250];
    assign mem_cpu_unused_i_TAB = chip_data_in[1293:1282];
    assign mem_cpu_unused_i_TDB = chip_data_in[1325:1294];
    assign mem_cpu_unused_i_TQB = chip_data_in[1357:1326];
    assign mem_cpu_unused_i_GWENA = chip_data_in[1358:1358];
    assign mem_cpu_unused_i_TGWENA = chip_data_in[1359:1359];
    assign mem_cpu_unused_i_TGWENB = chip_data_in[1360:1360];
    assign mem_cpu_unused_i_RETN = chip_data_in[1361:1361];
    assign mem_ib_unused_i_o = chip_data_in[1774:1518];
    assign mem_wb_unused_i_o = chip_data_in[2165:1909];
    assign mem_ob_unused_i_o = chip_data_in[2556:2300];
    assign mem_ps_unused_i_o = chip_data_in[2947:2691];

    //Make assignments for chip_data_out
    assign chip_data_out[3:0] = scan_clk_sel;
    assign chip_data_out[7:4] = scan_clk_out_sel;
    assign chip_data_out[8:8] = scan_clk_out_en;
    assign chip_data_out[9:9] = scan_ro0_en;
    assign chip_data_out[13:10] = scan_ro0_s;
    assign chip_data_out[15:14] = scan_ro0_fine;
    assign chip_data_out[16:16] = scan_ro1_en;
    assign chip_data_out[20:17] = scan_ro1_s;
    assign chip_data_out[22:21] = scan_ro1_fine;
    assign chip_data_out[23:23] = scan_ro0_syn_en;
    assign chip_data_out[27:24] = scan_ro0_syn_fine;
    assign chip_data_out[30:28] = scan_ro0_syn_div;
    assign chip_data_out[31:31] = scan_ro1_syn_en;
    assign chip_data_out[35:32] = scan_ro1_syn_fine;
    assign chip_data_out[38:36] = scan_ro1_syn_div;
    assign chip_data_out[40:39] = scan_clk_sel_syn;
    assign chip_data_out[41:41] = scan_test_wb_sel;
    assign chip_data_out[73:42] = scan_wb_data_o;
    assign chip_data_out[105:74] = scan_wb_addr_i;
    assign chip_data_out[106:106] = scan_wb_we;
    assign chip_data_out[138:107] = scan_wb_data_i;
    assign chip_data_out[139:139] = ext_ib_cenb_o;
    assign chip_data_out[140:140] = ext_ib_wenb_o;
    assign chip_data_out[149:141] = ext_ib_addr_o;
    assign chip_data_out[205:150] = ext_ib_data_o;
    assign chip_data_out[261:206] = ext_ib_data_i;
    assign chip_data_out[262:262] = ext_wb_cenb_o;
    assign chip_data_out[263:263] = ext_wb_wenb_o;
    assign chip_data_out[272:264] = ext_wb_addr_o;
    assign chip_data_out[328:273] = ext_wb_data_o;
    assign chip_data_out[384:329] = ext_wb_data_i;
    assign chip_data_out[385:385] = ext_ob_cenb_o;
    assign chip_data_out[386:386] = ext_ob_wenb_o;
    assign chip_data_out[395:387] = ext_ob_addr_o;
    assign chip_data_out[451:396] = ext_ob_data_o;
    assign chip_data_out[507:452] = ext_ob_data_i;
    assign chip_data_out[508:508] = ext_ps_cenb_o;
    assign chip_data_out[509:509] = ext_ps_wenb_o;
    assign chip_data_out[518:510] = ext_ps_addr_o;
    assign chip_data_out[574:519] = ext_ps_data_o;
    assign chip_data_out[630:575] = ext_ps_data_i;
    assign chip_data_out[634:631] = scan_tiles_block_sel;
    assign chip_data_out[635:635] = scan_tiles_clk_en;
    assign chip_data_out[636:636] = tiles_start_i;
    assign chip_data_out[637:637] = tiles_ext_en_i;
    assign chip_data_out[707:638] = tiles_test_config_i;
    assign chip_data_out[765:708] = tiles_data_config_i;
    assign chip_data_out[863:766] = tiles_ext_inputs_i;
    assign chip_data_out[927:864] = tiles_ext_result_o;
    assign chip_data_out[928:928] = tiles_ext_valid_o;
    assign chip_data_out[929:929] = tiles_done_o;
    assign chip_data_out[930:930] = dll0_closed_loop_en;
    assign chip_data_out[990:931] = dll0_open_loop_ctl;
    assign chip_data_out[991:991] = dll0_cpol_ctl;
    assign chip_data_out[992:992] = dll0_bypass;
    assign chip_data_out[993:993] = dll0_sample_bypass_i;
    assign chip_data_out[998:994] = dll0_sample_ctl_i;
    assign chip_data_out[1058:999] = dll0_scan_register;
    assign chip_data_out[1059:1059] = dll0_stable;
    assign chip_data_out[1060:1060] = dll0_lagging;
    assign chip_data_out[1061:1061] = dll0_leading;
    assign chip_data_out[1062:1062] = dll0_scan_cpol;
    assign chip_data_out[1063:1063] = dll0_scan_cpol_bypass;
    assign chip_data_out[1064:1064] = tile_to_mem_en;
    assign chip_data_out[1065:1065] = cpu_ctl_en;
    assign chip_data_out[1097:1066] = mem_cpu_unused_i_WENA;
    assign chip_data_out[1129:1098] = mem_cpu_unused_i_DA;
    assign chip_data_out[1132:1130] = mem_cpu_unused_i_EMAA;
    assign chip_data_out[1135:1133] = mem_cpu_unused_i_EMAB;
    assign chip_data_out[1136:1136] = mem_cpu_unused_i_TENA;
    assign chip_data_out[1137:1137] = mem_cpu_unused_i_BENA;
    assign chip_data_out[1138:1138] = mem_cpu_unused_i_TCENA;
    assign chip_data_out[1170:1139] = mem_cpu_unused_i_TWENA;
    assign chip_data_out[1182:1171] = mem_cpu_unused_i_TAA;
    assign chip_data_out[1214:1183] = mem_cpu_unused_i_TDA;
    assign chip_data_out[1246:1215] = mem_cpu_unused_i_TQA;
    assign chip_data_out[1247:1247] = mem_cpu_unused_i_TENB;
    assign chip_data_out[1248:1248] = mem_cpu_unused_i_BENB;
    assign chip_data_out[1249:1249] = mem_cpu_unused_i_TCENB;
    assign chip_data_out[1281:1250] = mem_cpu_unused_i_TWENB;
    assign chip_data_out[1293:1282] = mem_cpu_unused_i_TAB;
    assign chip_data_out[1325:1294] = mem_cpu_unused_i_TDB;
    assign chip_data_out[1357:1326] = mem_cpu_unused_i_TQB;
    assign chip_data_out[1358:1358] = mem_cpu_unused_i_GWENA;
    assign chip_data_out[1359:1359] = mem_cpu_unused_i_TGWENA;
    assign chip_data_out[1360:1360] = mem_cpu_unused_i_TGWENB;
    assign chip_data_out[1361:1361] = mem_cpu_unused_i_RETN;
    assign chip_data_out[1362:1362] = mem_cpu_unused_o_CENYA;
    assign chip_data_out[1394:1363] = mem_cpu_unused_o_WENYA;
    assign chip_data_out[1406:1395] = mem_cpu_unused_o_AYA;
    assign chip_data_out[1438:1407] = mem_cpu_unused_o_DYA;
    assign chip_data_out[1439:1439] = mem_cpu_unused_o_CENYB;
    assign chip_data_out[1471:1440] = mem_cpu_unused_o_WENYB;
    assign chip_data_out[1483:1472] = mem_cpu_unused_o_AYB;
    assign chip_data_out[1515:1484] = mem_cpu_unused_o_DYB;
    assign chip_data_out[1516:1516] = mem_cpu_unused_o_GWENYA;
    assign chip_data_out[1517:1517] = mem_cpu_unused_o_GWENYB;
    assign chip_data_out[1774:1518] = mem_ib_unused_i_o;
    assign chip_data_out[1908:1775] = mem_ib_unused_o_i;
    assign chip_data_out[2165:1909] = mem_wb_unused_i_o;
    assign chip_data_out[2299:2166] = mem_wb_unused_o_i;
    assign chip_data_out[2556:2300] = mem_ob_unused_i_o;
    assign chip_data_out[2690:2557] = mem_ob_unused_o_i;
    assign chip_data_out[2947:2691] = mem_ps_unused_i_o;
    assign chip_data_out[3081:2948] = mem_ps_unused_o_i;
    assign chip_data_out[3082:3082] = mem_dummy_dll;

    // If you reached this part of the file, good job :). Hopefully you get a feel for how useful autogeneration is!

endmodule // scan_module
