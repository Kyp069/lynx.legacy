//-------------------------------------------------------------------------------------------------
// This file is part of the Lynx 48K/96K/96Kscorpion implementation by Kyp <kyp069@gmail.com>
// https://github.com/Kyp069/lynx
//
//  This program is free software; you can redistribute it and/or modify it under the terms 
//  of the GNU General Public License as published by the Free Software Foundation;
//  either version 3 of the License, or (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY;
//  without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
//  See the GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License along with this program;
//  if not, If not, see <https://www.gnu.org/licenses/>.
//-------------------------------------------------------------------------------------------------
module dprf
//-------------------------------------------------------------------------------------------------
#
(
	parameter KB = 0,
	parameter DW = 8,
	parameter FN = ""
)
(
	input  wire                      clock,
	input  wire[$clog2(KB*1024)-1:0] a1,
	input  wire[             DW-1:0] d1,
	output reg [             DW-1:0] q1,
	input  wire                      w1,
	input  wire[$clog2(KB*1024)-1:0] a2,
	input  wire[             DW-1:0] d2,
	output reg [             DW-1:0] q2,
	input  wire                      w2
);
//-------------------------------------------------------------------------------------------------

reg[DW-1:0] dpr[(KB*1024)-1:0];
initial if(FN != "") $readmemh(FN, dpr, 0);

always @(posedge clock) begin q1 <= dpr[a1]; if(we1) dpr[a1] <= d1; end
always @(posedge clock) begin q2 <= dpr[a2]; if(we2) dpr[a2] <= d2; end

//-------------------------------------------------------------------------------------------------
endmodule
//-------------------------------------------------------------------------------------------------
