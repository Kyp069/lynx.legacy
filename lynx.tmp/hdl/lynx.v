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
module lynx
//-------------------------------------------------------------------------------------------------
(
	input  wire       ramX,
	input  wire       romS,
	input  wire       casM,

	input  wire       clock,
	input  wire       pe06M,
	input  wire       peM75,
	input  wire       pe04M,
	input  wire       ne04M,

	input  wire       reset,
	output wire       mreq,
	output wire       iorq,
	output wire       m1,
	output wire       rd,
	output wire       wr,
	output wire[15:0] a,
	input  wire[ 7:0] d,
	output wire[ 7:0] q,

	output wire       hsync,
	output wire       vsync,
	output wire       r,
	output wire       g,
	output wire       b,

	input  wire       tape,
	output wire[ 9:0] sound,

	input  wire[ 7:0] key,

	input  wire[ 5:0] joy0,
	input  wire[ 5:0] joy1
);
//-------------------------------------------------------------------------------------------------

reg[7:0] reg7F;
wire wr7F = !iorq && !wr && a[13] && a[6:0] == 7'h7F;
always @(negedge reset, posedge clock) if(!reset) reg7F <= 1'd0; else if(pe04M) if(wr7F) reg7F <= q;

//-------------------------------------------------------------------------------------------------

reg[5:1] reg80;
wire wr80 = !iorq && !wr && a[7] && !a[6] && !a[2] && !a[1];
always @(negedge reset, posedge  clock) if(!reset) reg80 <= 1'd0; else if(pe04M) if(wr80) reg80 <= q[5:1];

//-------------------------------------------------------------------------------------------------

reg[5:0] reg84;
wire wr84 = !iorq && !wr && a[7] && !a[6] &&  a[2] && !a[1];
always @(posedge clock) if(pe04M) if(wr84) reg84 <= q[5:0];

//-------------------------------------------------------------------------------------------------

reg fdcRom;
wire wr58 = !iorq && !wr && a[6:0] == 7'h58;
always @(posedge clock, negedge reset) if(!reset) fdcRom <= 1'b0; else if(pe04M) if(wr58) fdcRom <= q[4];

wire[7:0] rom00xQ;
wire[7:0] rom010Q;
wire[7:0] rom111Q;

wire[15:0] ramA = ramX ? a : { 2'b00, a[14], a[12:0] };
wire[ 7:0] ramQ;
wire       ramW = !mreq && !wr && !reg7F[0];

wire[12:0] vmmA = { crtcMa[10:5], crtcRa[1:0], crtcMa[4:0] };

wire[ 7:0] vrbQ1;
wire[13:0] vrbA1 = { vduB[0], vmmA };

wire[ 7:0] vrbQ2;
wire[13:0] vrbA2 = { a[14], a[12:0] };
wire       vrbW2 = !mreq && !wr && reg7F[1] && reg80[5];

wire[ 7:0] vggQ1;
wire[13:0] vggA1 = { vduB[0], vmmA };

wire[ 7:0] vggQ2;
wire[13:0] vggA2 = { a[14], a[12:0] };
wire       vggW2 = !mreq && !wr && reg7F[2] && reg80[5];

rom #(16, "../rom/rom00x.hex") rom00x(clock, a[13:0], rom00xQ);
//rom #(16, "../rom/rom010.hex") rom010(clock, { (romS & a[14]) ^ a[13], a[12:0] }, rom010Q);
rom #(8, "../rom/rom010.hex") rom010(clock, a[12:0], rom010Q);
rom #(8, "../rom/dosrom.hex") rom111(clock, a[12:0], rom111Q);
ram #(64) ram(clock, ramA, q, ramQ, ramW);
dprs #(16) vrb(clock, vrbA1, vrbQ1, vrbA2, q, vrbQ2, vrbW2);
dprs #(16) vgg(clock, vggA1, vggQ1, vggA2, q, vggQ2, vggW2);

//-------------------------------------------------------------------------------------------------

wire crtcCs = !(!iorq && !wr && a[7] && !a[6] && a[2] && a[1]);
wire crtcRs = a[0];
wire crtcRw = wr;
wire crtcDe;
wire cursor;

wire[13:0] crtcMa;
wire[ 4:0] crtcRa;

UM6845R crtc
(
	.TYPE   (1'b0   ),
	.CLOCK  (clock  ),
	.CLKEN  (peM75  ),
	.nRESET (reset  ),
	.ENABLE (1'b1   ),
	.nCS    (crtcCs ),
	.R_nW   (crtcRw ),
	.RS     (crtcRs ),
	.DI     (q      ),
	.DO     (       ),
	.HSYNC  (hsync  ),
	.VSYNC  (vsync  ),
	.DE     (crtcDe ),
	.FIELD  (       ),
	.CURSOR (cursor ),
	.MA     (crtcMa ),
	.RA     (crtcRa )
);

//-------------------------------------------------------------------------------------------------

wire altg = reg80[4];

wire[7:0] vduDi = vduB[1] ? (!casM || !reg80[3] ? vggQ1 : 8'h00) : (!casM || !reg80[2] ? vrbQ1 : 8'h00);
wire[1:0] vduB;

video video
(
	.clock  (clock  ),
	.hsync  (hsync  ),
	.ce     (pe06M  ),
	.de     (crtcDe ),
	.altg   (altg   ),
	.d      (vduDi  ),
	.r      (r      ),
	.g      (g      ),
	.b      (b      ),
	.bank   (vduB   )
);

//-------------------------------------------------------------------------------------------------

wire irq = ~cursor;

wire[7:0] cpuD
	= !mreq && !reg7F[4] && a[15:14] == 2'b00 ? rom00xQ
	: !mreq && !reg7F[4] && a[15:13] == 3'b010 ? rom010Q
	: !mreq && !reg7F[4] && !fdcRom && a[15:13] == 3'b111 ? rom111Q
	: !mreq && !reg7F[5] ? ramQ
	: !mreq &&  reg7F[6] && !reg80[3] ? vggQ2
	: !mreq &&  reg7F[6] && !reg80[2] ? vrbQ2
	: !mreq ? 8'hFF
	: !iorq && a[7:0] == 8'h80 ? { key[7:1], reg80[1] ? tape : key[0] }
	: !iorq && a[6:0] == 8'h7A ? { 2'b11, joy0 }
	: !iorq && a[6:0] == 8'h7B ? { 2'b11, joy1 }
	: d;

cpu cpu
(
	.clock  (clock  ),
	.ne     (ne04M  ),
	.pe     (pe04M  ),
	.reset  (reset  ),
	.iorq   (iorq   ),
	.mreq   (mreq   ),
	.irq    (irq    ),
	.m1     (m1     ),
	.rd     (rd     ),
	.wr     (wr     ),
	.d      (cpuD   ),
	.q      (q      ),
	.a      (a      )
);

//-------------------------------------------------------------------------------------------------

assign sound = { 2'b00, {6{tape}} } + { 2'b00, reg84 };

//-------------------------------------------------------------------------------------------------
endmodule
//-------------------------------------------------------------------------------------------------
