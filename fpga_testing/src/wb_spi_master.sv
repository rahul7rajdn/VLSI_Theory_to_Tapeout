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

module wb_spi_slave (
    input  clk_i,
    input  nreset_i,

    //SPI interface
    input  spi_mosi,
    input  spi_ss,
    input  spi_sck,
    output spi_miso,

    //WishBone Interface
    input wb_ack_i,
    input [WORD_SIZE-1:0] wb_dat_i,
    output logic wb_cyc_o,
    output logic wb_stb_o,
    output logic wb_we_o,
    output logic [3:0] wb_sel_o,
    output logic [WORD_SIZE-1:0] wb_addr_o,
    output logic [WORD_SIZE-1:0] wb_dat_o
);

    logic [WORD_SIZE-1:0] dat_o;
    logic data_enable,spi_active;
    logic wb_we, wb_stb;

    // SPI Slave Core
    spi_slave spi0 (
        .clk_i            (clk_i   ),
        .nreset_i(nreset_i),

        .mosi           (spi_mosi),
        .ss             (spi_ss),
        .sck            (spi_sck),
        .miso           (spi_miso),

        .data_bus_r     ({dat_o[7:0],dat_o[15:8],dat_o[23:16],dat_o[WORD_SIZE-1:24]}),
        .data_bus_w     ({wb_dat_i[7:0],wb_dat_i[15:8],wb_dat_i[23:16],wb_dat_i[WORD_SIZE-1:24]}),

        .data_enable    (data_enable),
        .SSEL_active(spi_active),
        .load_data_miso (wb_ack_i)
    );

    typedef enum logic [3:0] {S_IDLE, S_ADDRES,S_MODE,S_WRITE,
        S_READ,S_WAIT,S_WAIT_ACK_RD,
        S_WAIT_ACK_WR,S_ADDR_INC
    } state_e;

    state_e state, next_state;


    always_ff @(posedge clk_i, negedge nreset_i) begin
        if (!nreset_i)
            state <= S_IDLE;
        else
            state <= next_state;
    end

    logic rd,addr_enable,addr_inc;
    logic rd_nwr;

    assign wb_cyc_o = wb_stb_o;

    always_comb begin
        case(state)
            S_IDLE:
                if(data_enable)
                    next_state = S_ADDRES;
                else
                    next_state = S_IDLE;
            S_ADDRES:
                if(~spi_active)
                    next_state = S_IDLE;
                else if (rd_nwr)
                    next_state = S_READ;
                else if (~rd_nwr)
                    next_state = S_WAIT;
                else
                    next_state = S_ADDRES;
            S_READ:
                if(~spi_active)
                    next_state = S_IDLE;
                else
                    next_state = S_WAIT_ACK_RD;
            S_WAIT:
                if(~spi_active)
                    next_state = S_IDLE;
                else if (data_enable & ~rd_nwr)
                    next_state = S_WRITE;
                else if (data_enable)
                    next_state = S_MODE;
                else
                    next_state = S_WAIT;
            S_WRITE:
                if(~spi_active)
                    next_state = S_IDLE;
                else
                    next_state = S_WAIT_ACK_WR;
            S_WAIT_ACK_RD :
                if(~spi_active)
                    next_state = S_IDLE;
                else if(wb_ack_i)
                    next_state = S_ADDR_INC;
                else
                    next_state = S_WAIT_ACK_RD;
            S_WAIT_ACK_WR :
                if(~spi_active)
                    next_state = S_IDLE;
                else if(wb_ack_i & ~rd_nwr)
                    next_state = S_ADDR_INC;
                else
                    next_state = S_WAIT_ACK_WR;
            S_ADDR_INC :
                if(~spi_active)
                    next_state = S_IDLE;
                else if(rd_nwr)
                    next_state = S_WAIT;
                else if(~rd_nwr)
                    next_state = S_MODE;
                else
                    next_state = S_IDLE;
            default:
                next_state = S_IDLE;
        endcase
    end
    logic rd_nwr_w, addr_inc_w, addr_enable_w;
    always_comb begin
        case(next_state)
            S_IDLE :
                {addr_enable_w,wb_we,rd,wb_stb,addr_inc_w,rd_nwr_w} = {1'b0,1'b0,1'b0,1'b0,1'b0,1'b0};
            S_ADDRES :
                {addr_enable_w,wb_we,rd,wb_stb,addr_inc_w,rd_nwr_w} = {1'b1,1'b0,1'b0,1'b0,1'b0,dat_o[0]};
            S_MODE :
                {addr_enable_w,wb_we,rd,wb_stb,addr_inc_w,rd_nwr_w} = {1'b0,1'b0,1'b0,1'b0,1'b0,1'b0};
            S_READ :
                {addr_enable_w,wb_we,rd,wb_stb,addr_inc_w,rd_nwr_w} = {1'b0,1'b0,1'b1,1'b1,1'b0,1'b0};
            S_WRITE :
                {addr_enable_w,wb_we,rd,wb_stb,addr_inc_w,rd_nwr_w} = {1'b0,1'b1,1'b0,1'b1,1'b0,1'b0};
            S_WAIT_ACK_RD :
                {addr_enable_w,wb_we,rd,wb_stb,addr_inc_w,rd_nwr_w} = {1'b0,1'b0,1'b0,1'b1,1'b0,1'b0};
            S_WAIT_ACK_WR :
                {addr_enable_w,wb_we,rd,wb_stb,addr_inc_w,rd_nwr_w} = {1'b0,1'b0,1'b0,1'b0,1'b0,1'b0};
            S_WAIT :
                {addr_enable_w,wb_we,rd,wb_stb,addr_inc_w,rd_nwr_w} = {1'b0,1'b0,1'b0,1'b0,1'b0,1'b0};
            S_ADDR_INC :
                {addr_enable_w,wb_we,rd,wb_stb,addr_inc_w,rd_nwr_w} = {1'b0,1'b0,1'b0,1'b0,1'b0,1'b0};
            default :
                {addr_enable_w,wb_we,rd,wb_stb,addr_inc_w,rd_nwr_w} = {1'b0,1'b0,1'b0,1'b0,1'b0,1'b0};
        endcase
    end

    always @(posedge clk_i or negedge nreset_i) begin
        if(!nreset_i) begin
            wb_sel_o <= '0;
            wb_dat_o <= '0;
            wb_stb_o <= '0;
            addr_enable <= '0;
            addr_inc <= '0;
            rd_nwr <= '0;
        end else begin
            wb_sel_o <= 4'b1111;
            wb_dat_o <= dat_o;
            wb_stb_o <= wb_stb;
            wb_we_o <= wb_we; 
            addr_enable <= addr_enable_w;
            addr_inc <= addr_inc_w;
            rd_nwr <= rd_nwr_w;
        end
    end

    always @(posedge clk_i or negedge nreset_i) begin
        if (!nreset_i) begin
            wb_addr_o <= 0;
        end else begin
            if (~spi_active)
                wb_addr_o <= 0;
            else if(addr_enable) begin
                wb_addr_o <= wb_dat_o[WORD_SIZE-1:1];
            end else if(addr_inc)
                wb_addr_o <= wb_addr_o + 1'b1;
            else begin
                wb_addr_o <= wb_addr_o;
            end
        end
    end

endmodule


