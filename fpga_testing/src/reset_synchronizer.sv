`timescale 1ns / 1ps
///////////////////////////////////////////////////////////////////////////////////////////////////
// Company:     Georgia Institute of Technology
// Project:     Generic
// Engineer:    Seha
//***********************************************************************************************//
// Create Date: 4/21/2023
// Module Name: reset_synchronizer 
//
// Description: Reset synchronizer to get rid of recovery removal problems, and synchronize your
//              reset with a given clock. Output reset can be used in always blocks with async reset.
//             
//              Note(s):
//              --> If you use this module, use the following commands during synthesis:
//                  set enable_recovery_removal_arcs false
//                  set timing_disable_recovery_removal_checks false
//              --> Original author is Julian Arenas.
//
//***********************************************************************************************//
//              TODO:
//
//***********************************************************************************************//
// Copyright 2022 PsyLab
///////////////////////////////////////////////////////////////////////////////////////////////////

module reset_synchronizer (
    input  logic clk_i,
    input  logic rstna_i,
    output logic rstn_o
);
   reg rff1;

   always @(posedge clk_i or negedge rstna_i) begin
      if (!rstna_i)     {rstn_o, rff1} <= 2'b00;
      else              {rstn_o, rff1} <= {rff1, 1'b1};
    end

endmodule