module signal_sync (
    input  logic clk_i,
    input  logic nreset_async_i,
    input  logic async_signal_i,
    output logic signal_sync_o
);

    logic signal_sync;
    logic nreset, r_sync;

    always_ff @(posedge clk_i or negedge nreset_async_i) begin
        if (!nreset_async_i) begin
            {nreset, r_sync} <= 2'b00;
        end else begin
            {nreset, r_sync} <= {r_sync,1'b1};
        end
    end

    always_ff @(posedge clk_i or negedge nreset) begin
        if (!nreset) begin
            {signal_sync_o, signal_sync} <= '0;
        end else begin
            {signal_sync_o,signal_sync} <= {signal_sync,async_signal_i};
        end
    end

endmodule