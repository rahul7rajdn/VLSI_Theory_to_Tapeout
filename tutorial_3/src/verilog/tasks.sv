//File containing simple verification tasks
//The tasknames in this example are unimaginative and undescriptive.
//Please use meaningful task names in your work :)

task initialize_signals();
    begin
        #OFFSET rst_i=1'b1;
        clk_i=1'b0;
        #OFFSET go_i=1'b0;
        #OFFSET wb_i=1'b0;
    end
endtask

task reset_signals();
    begin
        repeat (10) @(posedge clk_i);
        initialize_signals();
    end
endtask

task toggle_go_i();
    begin
        @(posedge clk_i);
        #OFFSET rst_i=1'b0;
        repeat (5) begin
            @(posedge clk_i);
            #OFFSET go_i=~go_i;
        end
    end
endtask

task toggle_wb_i();
    begin
        @(posedge clk_i);
        #OFFSET rst_i=1'b0;
        repeat (5) begin
            @(posedge clk_i);
            #OFFSET wb_i=~wb_i;
        end
    end
endtask

task all_transition_wait();
    begin
        @(posedge clk_i);
        #OFFSET rst_i=1'b0;
        repeat (2) begin
            @(posedge clk_i);
            #OFFSET go_i=~go_i;
        end
        reset_signals();
    end
endtask

task all_transition_wb();
    begin
        @(posedge clk_i);
        #OFFSET rst_i=1'b0;
        repeat (2) begin
            @(posedge clk_i);
            #OFFSET go_i=~go_i;
        end
        repeat (2) begin
            @(posedge clk_i);
            #OFFSET wb_i=~wb_i;
        end
        reset_signals();
    end
endtask

task reset_state_reset_go();
    begin
        @(posedge clk_i);
        #OFFSET rst_i=1'b0;
        repeat (2) begin
            @(posedge clk_i);
            #OFFSET go_i=~go_i;
            #OFFSET rst_i=~rst_i;
        end
        reset_signals();
    end
endtask

task read_state_reset();
    begin
        @(posedge clk_i);
        #OFFSET rst_i=1'b0;
        @(posedge clk_i);
        #OFFSET go_i=1'b1;
        @(posedge clk_i);
        #OFFSET go_i=1'b0;
        #OFFSET rst_i=1'b1;
        @(posedge clk_i);
        #OFFSET rst_i=1'b0;
        reset_signals();
    end
endtask

task wait_state_reset();
    begin
        @(posedge clk_i);
        /* #OFFSET rst_i=1'b0; */
        rst_i=1'b0;
        repeat (2) begin
            @(posedge clk_i);
            /* #OFFSET go_i=~go_i; */
            go_i=~go_i;
        end
        repeat (2) begin
            @(posedge clk_i);
            #OFFSET rst_i=~rst_i;
        end
        reset_signals();
    end
endtask

task wait_state_late_reset();
    begin
        @(posedge clk_i);
        #OFFSET rst_i=1'b0;
        repeat (2) begin
            @(posedge clk_i);
            #OFFSET go_i=~go_i;
        end
        repeat (2) @(posedge clk_i);
        repeat (2) begin
            @(posedge clk_i);
            #OFFSET rst_i=~rst_i;
        end
        reset_signals();
    end
endtask

task all_transition();
    begin
        @(posedge clk_i);
        #OFFSET rst_i=1'b0;
        all_transition_wait();
        all_transition_wb();
    end
endtask

task all_state_reset();
    begin
        @(posedge clk_i);
        #OFFSET rst_i=1'b0;
        reset_state_reset_go();
        read_state_reset();
        wait_state_reset();
        wait_state_late_reset();
    end
endtask

task all_test();
    begin
        @(posedge clk_i);
        #OFFSET rst_i=1'b0;
        all_transition();
        all_state_reset();
    end
endtask
