//File containing simple verification tasks
//The tasknames in this example are unimaginative and undescriptive.
//Please use meaningful task names in your work :)

task initialize_signals();
    begin
        rst_i  = 1'b1;
        clk_i  = 1'b0;
        valid_i = 1'b0;
        a_i    = '0;
        b_i    = '0;
    end
endtask

task reset_signals();
    begin
        repeat (10) @(posedge clk_i);
        initialize_signals();
    end
endtask

task gcd_15_9();
    begin
        @(posedge clk_i);
        rst_i<=1'b0;
        @(posedge clk_i);
        valid_i<=1'b1;
        a_i<=15;
        b_i<=9;
        @(posedge clk_i);
        valid_i<=1'b0;
        a_i<=0;
        b_i<=0;
        @(posedge valid_o);
        reset_signals();
    end
endtask

task gcd_60_84();
    begin
        @(posedge clk_i);
        rst_i<=1'b0;
        @(posedge clk_i);
        valid_i<=1'b1;
        a_i<=60;
        b_i<=84;
        @(posedge clk_i);
        valid_i<=1'b0;
        a_i<=0;
        b_i<=0;
        @(posedge valid_o);
        reset_signals();
    end
endtask
