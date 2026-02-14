class fsm_driver;
    // Handle for interface
    // - Why is the virtual keyword used ?
    virtual fsm_if vif;

    function new(virtual fsm_if dut_if);
        $display("Initialized Driver");
        this.vif = dut_if;
    endfunction

    // Initialize rst, go, and wb signals
    // - Why is this needed?
    // - What would the value of rst, go, and wb be if we don't "init" them?
    task initialize_signals();
        begin
            vif.rst=1'b1;
            vif.go=1'b0;
            vif.wb=1'b0;
        end
    endtask

    // reset signals
    task reset_signals();
        begin
            repeat (10) @(posedge vif.clk);
            initialize_signals();
        end
    endtask

    /////////////////////////////////////
    ///        Directed Tests         ///
    /////////////////////////////////////
    // Go over each task and think about why we are assigning the values we do
    task toggle_go_i();
        begin
            @(posedge vif.clk);
            vif.rst=1'b0;
            repeat (5) begin
                @(posedge vif.clk);
                vif.go=~vif.go;
            end
        end
    endtask
    task toggle_wb_i();
        begin
            @(posedge vif.clk);
            vif.rst=1'b0;
            repeat (5) begin
                @(posedge vif.clk);
                vif.wb=~vif.wb;
            end
        end
    endtask
    task all_transition_wait();
        begin
            @(posedge vif.clk);
            vif.rst=1'b0;
            repeat (2) begin
                @(posedge vif.clk);
                vif.go=~vif.go;
            end
            reset_signals();
        end
    endtask
    task all_transition_wb();
        begin
            @(posedge vif.clk);
            vif.rst=1'b0;
            repeat (2) begin
                @(posedge vif.clk);
                vif.go=~vif.go;
            end
            repeat (2) begin
                @(posedge vif.clk);
                vif.wb=~vif.wb;
            end
            reset_signals();
        end
    endtask
    task reset_state_reset_go();
        begin
            @(posedge vif.clk);
            vif.rst=1'b0;
            repeat (2) begin
                @(posedge vif.clk);
                vif.go=~vif.go;
                vif.rst=~vif.rst;
            end
            reset_signals();
        end
    endtask
    task read_state_reset();
        begin
            @(posedge vif.clk);
            vif.rst=1'b0;
            @(posedge vif.clk);
            vif.go=1'b1;
            @(posedge vif.clk);
            vif.go=1'b0;
            vif.rst=1'b1;
            @(posedge vif.clk);
            vif.rst=1'b0;
            reset_signals();
        end
    endtask
    task wait_state_reset();
        begin
            @(posedge vif.clk);
            vif.rst=1'b0;
            repeat (2) begin
                @(posedge vif.clk);
                vif.go=~vif.go;
            end
            repeat (2) begin
                @(posedge vif.clk);
                vif.rst=~vif.rst;
            end
            reset_signals();
        end
    endtask
    task wait_state_late_reset();
        begin
            @(posedge vif.clk);
            vif.rst=1'b0;
            repeat (2) begin
                @(posedge vif.clk);
                vif.go=~vif.go;
            end
            repeat (2) @(posedge vif.clk);
            repeat (2) begin
                @(posedge vif.clk);
                vif.rst=~vif.rst;
            end
            reset_signals();
        end
    endtask
    task all_transition();
        begin
            @(posedge vif.clk);
            vif.rst=1'b0;
            all_transition_wait();
            all_transition_wb();
        end
    endtask
    task all_state_reset();
        begin
            @(posedge vif.clk);
            vif.rst=1'b0;
            reset_state_reset_go();
            read_state_reset();
            wait_state_reset();
            wait_state_late_reset();
        end
    endtask
    task all_test();
        begin
            @(posedge vif.clk);
            vif.rst=1'b0;
            all_transition();
            all_state_reset();
        end
    endtask

    /////////////////////////////////////
    ///        Randomized Test        ///
    /////////////////////////////////////
    // In this particular example random inputs aren't extremely helpful
    // due to the simplicity of the design
    // - Think about how this can become exponentially more useful on higher complexity
    //   designs... Can you guarantee to find every corner case for your design? What's
    //   a better alternative than hardcoding all possible corner cases?
    task random_test();
        begin
            vif.rst = 1'b0;
            repeat(4)
            begin
                @(posedge vif.clk);
                // assign values
                vif.go = {$random} % 2;
                vif.wb = {$random} % 2;
                
                // wait until fsm is done (only if it started :))
                if (vif.go)
                    while (!vif.ds) @(posedge vif.clk);
            end
        end
    endtask
endclass