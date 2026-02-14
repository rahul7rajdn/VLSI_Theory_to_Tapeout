class fsm_monitor;
    // DUT Interface
    virtual fsm_if vif;

    // constructor
    function new(virtual fsm_if dut_if);
        $display("Initialized Monitor");
        this.vif = dut_if;
    endfunction

    // for now the monitor will just display all the interface signals on every posedge
    task run(integer fd);
        $display("Running Monitor...");
        forever begin
            // sample at every posedge
            @(posedge vif.clk);
            $fdisplay
            (
                fd, 
                "time=%5d, rst=%b, go=%b, wb=%b, rd=%b, ds=%b",
                $time, vif.rst, vif.go, vif.wb, vif.rd, vif.ds
            );
        end
    endtask
endclass