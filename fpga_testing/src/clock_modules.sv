
module clk_selection (
    input clk0_i,
    input clk1_i,
    input clk2_i,
    input clk3_i,
    input [1:0] sel,
    output logic clk_o
);

    always_comb begin
        case(sel[1:0])
            2'h0: clk_o = clk0_i;
            2'h1: clk_o = clk1_i;
            2'h2: clk_o = clk2_i;
            2'h3: clk_o = clk3_i;
        endcase
    end

endmodule


module clk_div_ring #(
    parameter N_COUNTER = 16
)(
    input clk_i,
    input nreset_i,
    input [3:0] clk_sel_i,
    output logic div_clk_o
);

    logic [N_COUNTER-1:0]ring_cnt;

    always_ff @(posedge clk_i or negedge nreset_i) begin
        if(!nreset_i)
            ring_cnt <= 16'h0;
        else begin
            ring_cnt <= ring_cnt + 1'b1;
        end
    end

    // logic [N_COUNTER-1:0] ring_cnt;
    // logic [N_COUNTER-1:0] cnt;

    // DFCND2 cnt_reg0 ( .D(cnt[0]), .CP(clk_i), .CDN(nreset_i), .Q(ring_cnt[0]), .QN(cnt[0]) );

    // generate
    //     genvar j;
    //     for(j=0; j<N_COUNTER-1;j = j+1) begin
    //         DFCND2 cnt_reg ( .D(cnt[j+1]), .CP(ring_cnt[j]), .CDN(nreset_i), .Q(ring_cnt[j+1]), .QN(cnt[j+1]) );
    //     end
    // endgenerate


    always_comb begin
        case(clk_sel_i)
            4'h0:div_clk_o = ring_cnt[0];
            4'h1:div_clk_o = ring_cnt[1];
            4'h2:div_clk_o = ring_cnt[2];
            4'h3:div_clk_o = ring_cnt[3];
            4'h4:div_clk_o = ring_cnt[4];
            4'h5:div_clk_o = ring_cnt[5];
            4'h6:div_clk_o = ring_cnt[6];
            4'h7:div_clk_o = ring_cnt[7];
            4'h8:div_clk_o = ring_cnt[8];
            4'h9:div_clk_o = ring_cnt[9];
            4'hA:div_clk_o = ring_cnt[10];
            4'hB:div_clk_o = ring_cnt[11];
            4'hC:div_clk_o = ring_cnt[12];
            4'hD:div_clk_o = ring_cnt[13];
            4'hE:div_clk_o = ring_cnt[14];
            4'hF:div_clk_o = ring_cnt[15];
        endcase
    end

endmodule

