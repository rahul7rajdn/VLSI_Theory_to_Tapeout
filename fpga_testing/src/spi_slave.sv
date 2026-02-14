/*
* Copyright 2016-2020 MATRIX Labs
* MATRIX Labs  [http://creator.matrix.one]
* Authors: Andres Calderon <andres.calderon@admobilize.com>
*          Kevin Patiño    <kevin.patino@admobilize.com>
*
* This file is part of MATRIX Creator HDL for Spartan 6
*
* MATRIX Creator HDL is like free software: you can redistribute
* it and/or modify it under the terms of the GNU General Public License
* as published by the Free Software Foundation, either version 3 of the
* License, or (at your option) any later version.

* This program is distributed in the hope that it will be useful, but
* WITHOUT ANY WARRANTY; without even the implied warranty of
* MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
* General Public License for more details.

* You should have received a copy of the GNU General Public License along
* with this program.  If not, see <http://www.gnu.org/licenses/>.
*/

// `include "global_constants.svh"

module spi_slave (
    input clk_i,
    input nreset_i,

    input mosi,
    input ss,
    input sck,
    input [WORD_SIZE-1:0] data_bus_w,

    output miso,
    output logic [WORD_SIZE-1:0] data_bus_r,
    output logic data_enable,
    output SSEL_active,
    input load_data_miso
);

    logic [2:0] SCKr; always @(posedge clk_i)   SCKr <= {SCKr[1:0], sck};

    logic [2:0] SSELr; always @(posedge clk_i) SSELr <= {SSELr[1:0], ss};

    logic [1:0] MOSIr; always @(posedge clk_i) MOSIr <= {MOSIr[0], mosi};

    logic SCK_risingedge;
    assign SCK_risingedge = (SCKr[2:1]==2'b01); // now we can detect SCK rising edges

    assign SSEL_active = ~SSELr[1]; // SSEL is active low

    logic SSEL_startmessage;
    assign SSEL_startmessage = (SSELr[2:1]==2'b10); // message starts at falling edge

    logic MOSI_data;
    assign MOSI_data = MOSIr[1];

    logic [$clog2(WORD_SIZE):0] counter;
    logic shift_enable,counter_reset;

    always_ff @(posedge clk_i or negedge nreset_i) begin
        if (!nreset_i)
            counter <= 0;
        else begin
            if(counter_reset)
                counter <= '0;
            else if(SCK_risingedge)
                counter <= counter + 1;
            else
                counter <= counter;
        end
    end

    typedef enum logic [2:0] {S_IDLE,S_START_WORD,
        S_SERDES_PRESAMPLE,S_SERDES_SAMPLE,S_COMPLETED
    } state_e;

    state_e state, next_state;

    always_ff @(posedge clk_i, negedge nreset_i) begin
        if (!nreset_i)
            state <= S_IDLE;
        else
            state <= next_state;
    end

    always_comb begin
        case(state)
            S_IDLE :
                if(SSEL_startmessage)
                    next_state = S_START_WORD;
                else
                    next_state = S_IDLE;
            S_START_WORD :
                if(!SSEL_active)
                    next_state = S_IDLE;
                else
                    next_state = S_SERDES_PRESAMPLE;
            S_SERDES_PRESAMPLE :
                if(!SSEL_active)
                    next_state = S_IDLE;
                else if(SCK_risingedge)
                    next_state = S_SERDES_SAMPLE;
                else
                    next_state = S_SERDES_PRESAMPLE;
            S_SERDES_SAMPLE :
                if(!SSEL_active)
                    next_state = S_IDLE;
                else if(counter==WORD_SIZE)
                    next_state = S_COMPLETED;
                else
                    next_state = S_SERDES_PRESAMPLE;
            S_COMPLETED :
                if(!SSEL_active)
                    next_state = S_IDLE;
                else
                    next_state = S_START_WORD;
            default:
                next_state = S_IDLE;
        endcase
    end

    always_comb begin
        case(state)
            S_IDLE:begin
                counter_reset = 1'b1;
                data_enable   = 1'b0;
                shift_enable  = 1'b0;
            end
            S_SERDES_SAMPLE:begin
                shift_enable = 1'b1;
                data_enable   = 1'b0;
                counter_reset = 1'b0;
            end
            S_COMPLETED : begin
                shift_enable = 1'b0;
                data_enable   = 1'b1;
                counter_reset = 1'b1;
            end
            default : begin
                shift_enable  = 1'b0;
                data_enable   = 1'b0;
                counter_reset = 1'b0;
            end
        endcase
    end

    always @(posedge clk_i or negedge nreset_i) begin
        if (!nreset_i)
            data_bus_r <= 0;
        else begin
            if (~SSEL_active)
                data_bus_r <= 0;
            else if(shift_enable)
                data_bus_r <= {data_bus_r[WORD_SIZE-2:0],MOSI_data};
            else
                data_bus_r <= data_bus_r;
        end
    end

    logic [WORD_SIZE-1:0] MISOr;
    assign miso = MISOr[WORD_SIZE-1];

    always @(posedge clk_i or negedge nreset_i) begin
        if (!nreset_i)
            MISOr <= 0;
        else begin
            if(~SSEL_active)
                MISOr <= 0;
            else if(load_data_miso)
                MISOr <= data_bus_w;
            else if (shift_enable)
                MISOr <= {MISOr[WORD_SIZE-2:0],1'b0};
            else
                MISOr <= MISOr;
        end
    end

endmodule


