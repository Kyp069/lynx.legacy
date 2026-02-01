`default_nettype none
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
module npp
//-------------------------------------------------------------------------------------------------
(
	input  wire       clock50,

	output wire[ 1:0] sync,
	output wire[23:0] rgb,

	input  wire       ear,

	output wire       i2sCk,
	output wire       i2sWs,
	output wire       i2sQ,

	input  wire       ps2kCk,
	input  wire       ps2kD,

	output wire       joyCk,
	output wire       joyLd,
	output wire       joyS,
	input  wire       joyQ,

	output wire       sdcCs,
	output wire       sdcCk,
	output wire       sdcMosi,
	input  wire       sdcMiso,

	output wire       dramCk,
	output wire       dramCe,
	output wire       dramCs,
	output wire       dramWe,
	output wire       dramRas,
	output wire       dramCas,

	output wire[ 1:0] led
);
//-------------------------------------------------------------------------------------------------

wire spiCk = sdcCk;
wire spiSs2;
wire spiSs3;
wire spiSs4;
wire spiSsIo;
wire spiMosi;
wire spiMiso;

substitute_mcu #(.sysclk_frequency(500)) controller
(
	.clk          (clock50),
	.reset_in     (1'b1   ),
	.reset_out    (       ),
	.spi_cs       (sdcCs  ),
	.spi_clk      (sdcCk  ),
	.spi_mosi     (sdcMosi),
	.spi_miso     (sdcMiso),
	.spi_req      (       ),
	.spi_ack      (1'b1   ),
	.spi_ss2      (spiSs2 ),
	.spi_ss3      (spiSs3 ),
	.spi_ss4      (spiSs4 ),
	.spi_srtc     (       ),
	.conf_data0   (spiSsIo),
	.spi_toguest  (spiMosi),
	.spi_fromguest(spiMiso),
	.ps2k_clk_in  (ps2kCk ),
	.ps2k_dat_in  (ps2kD  ),
	.ps2k_clk_out (       ),
	.ps2k_dat_out (       ),
	.ps2m_clk_in  (1'b1   ),
	.ps2m_dat_in  (1'b1   ),
	.ps2m_clk_out (       ),
	.ps2m_dat_out (       ),
	.joy1         (8'hFF  ),
	.joy2         (8'hFF  ),
	.joy3         (8'hFF  ),
	.joy4         (8'hFF  ),
	.rxd          (1'b0   ),
	.txd          (       ),
	.intercept    (       ),
	.buttons      (32'hFFFFFFFF),
	.c64_keys     (64'hFFFFFFFFFFFFFFFF)
);

localparam confStr =
{
	"Lynx;;",
	"O23,Model,48K,96K,96K Scorpion;",
	"O4,CAS2 mode,Normal,Level 9;",
	"O5,Tape polarity,Normal,Inverted;",
	"T1,Reset;",
	"V,V2.0;"
};

wire uiokCk;
wire uiokD;

wire[63:0] status;

wire novga;

user_io #(.STRLEN(114), .FEATURES(32'h2000), .SD_IMAGES(0)) user_io
(
	.conf_str        (confStr),
	.conf_addr       (       ),
	.conf_chr        (8'd0   ),
	.clk_sys         (clock50),
	.clk_sd          (clock50),
	.SPI_CLK         (spiCk  ),
	.SPI_SS_IO       (spiSsIo),
	.SPI_MOSI        (spiMosi),
	.SPI_MISO        (spiMiso),
	.ps2_kbd_clk     (uiokCk ),
	.ps2_kbd_data    (uiokD  ),
	.ps2_kbd_clk_i   (1'b0),
	.ps2_kbd_data_i  (1'b0),
	.ps2_mouse_clk   (),
	.ps2_mouse_data  (),
	.ps2_mouse_clk_i (1'b0),
	.ps2_mouse_data_i(1'b0),
	.sd_rd           (),
	.sd_wr           (),
	.sd_ack          (),
	.sd_ack_conf     (),
	.sd_ack_x        (),
	.sd_lba          (),
    .sd_conf         (),
	.sd_sdhc         (),
	.sd_buff_addr    (),
	.sd_din          (),
	.sd_din_strobe   (),
	.sd_dout         (),
	.sd_dout_strobe  (),
	.img_mounted     (),
	.img_size        (),
	.rtc             (),
	.ypbpr           (),
	.status          (status ),
	.buttons         (),
	.switches        (),
	.no_csync        (),
	.core_mod        (),
	.key_pressed     (),
	.key_extended    (),
	.key_code        (),
	.key_strobe      (),
	.kbd_out_data    (8'd0),
	.kbd_out_strobe  (1'b0),
	.mouse_x         (),
	.mouse_y         (),
	.mouse_z         (),
	.mouse_flags     (),
	.mouse_strobe    (),
	.mouse_idx       (),
	.joystick_0      (),
	.joystick_1      (),
	.joystick_2      (),
	.joystick_3      (),
	.joystick_4      (),
	.i2c_start       (),
	.i2c_read        (),
	.i2c_addr        (),
	.i2c_subaddr     (),
	.i2c_dout        (),
	.i2c_din         (8'hFF),
	.i2c_ack         (1'b0 ),
	.i2c_end         (1'b0 ),
	.serial_data     (8'd0),
	.serial_strobe   (1'd0),
	.joystick_analog_0(),
	.joystick_analog_1(),
	.scandoubler_disable(novga)
);

//-------------------------------------------------------------------------------------------------

wire      strb;
wire      make;
wire[7:0] code;

ps2k ps2k(clock50, uiokCk, uiokD, strb, make, code);

reg F9 = 1'b1;
always @(posedge clock50) if(strb) if(code == 8'h01) F9 <= make;

//-------------------------------------------------------------------------------------------------

wire[3:2] model = status[3:2];

reg[3:2] modelp;
always @(posedge clock50) modelp <= model;

reg models;
always @(posedge clock50) models <= model != modelp;

wire ramX = model != 2'd0;
wire romS = model == 2'd2;
wire casM = status[4];

//-------------------------------------------------------------------------------------------------

wire clock; // 24 MHz
wire power;

pll pll(clock50, clock, power);

reg[5:0] ce6;
always @(negedge clock) ce6 <= ce6+1'd1;

wire pe12M =  ce6[0];
wire pe06M = ~ce6[0] &  ce6[1];
wire peM75 = ~ce6[0] & ~ce6[1] & ~ce6[2] & ~ce6[3] &  ce6[4];

reg[3:0] ce4;
always @(negedge clock) if(pe04M) ce4 <= 1'd0; else ce4 <= ce4+1'd1;

wire pe04M =  ce4[0]          &  ce4[2];
wire ne04M = ~ce4[0] & ce4[1] & ~ce4[2];

//-------------------------------------------------------------------------------------------------

wire[9:0] sound;

i2s i2s(clock50, i2sCk, i2sWs, i2sQ, { 1'd0, sound, 5'd0 }, { 1'd0, sound, 5'd0 });

//-------------------------------------------------------------------------------------------------

wire[7:0] col;
wire[3:0] row;

keyboard keyboard(clock50, strb, make, code, row, col);

//-------------------------------------------------------------------------------------------------

wire[7:0] joystick0;
wire[7:0] joystick1;

joystick joystick(clock50, joyCk, joyLd, joyS, joyQ, joystick0, joystick1);

//-------------------------------------------------------------------------------------------------

wire reset = power && F9 && !status[1] && !models;

wire hsync;
wire vsync;
wire r;
wire g;
wire b;

wire tape = ear ^ status[5];

wire[5:0] joy0 = ~{ joystick0[4], 1'b0, joystick0[0], joystick0[1], joystick0[2], joystick0[3] };
wire[5:0] joy1 = ~{ joystick1[4], 1'b0, joystick1[0], joystick1[1], joystick1[2], joystick1[3] };

lynx lynx
(
	.ramX   (ramX   ),
	.romS   (romS   ),
	.casM   (casM   ),
	.clock  (clock  ),
	.pe06M  (pe06M  ),
	.peM75  (peM75  ),
	.pe04M  (pe04M  ),
	.ne04M  (ne04M  ),
	.reset  (reset  ),
	.hsync  (hsync  ),
	.vsync  (vsync  ),
	.r      (r      ),
	.g      (g      ),
	.b      (b      ),
	.tape   (tape   ),
	.sound  (sound  ),
	.col    (col    ),
	.row    (row    ),
	.joy0   (joy0   ),
	.joy1   (joy1   )
);

//-------------------------------------------------------------------------------------------------

wire[23:0] irgb;

osd #(.OSD_COLOR(3'b010), .BIG_OSD(1), .OUT_COLOR_DEPTH(8)) osd
(
	.clk_sys(clock  ),
	.ce     (1'b0   ),
	.SPI_SCK(spiCk  ),
	.SPI_SS3(spiSs3 ),
	.SPI_DI (spiMosi),
	.rotate (2'd0   ),
	.HBlank (1'b0   ),
	.VBlank (1'b0   ),
	.HSync  (hsync  ),
	.VSync  (vsync  ),
	.R_in   ({8{r}} ),
	.G_in   ({8{g}} ),
	.B_in   ({8{b}} ),
	.R_out  (irgb[23:16]),
	.G_out  (irgb[15: 8]),
	.B_out  (irgb[ 7: 0])
);

scandoubler #(.RGBW(24)) scandoubler
(
	.clock  (clock  ),
	.enable (~novga ),
	.ice    (pe06M  ),
	.isync  ({ vsync, hsync }),
	.irgb   (irgb   ),
	.oce    (pe12M  ),
	.osync  (sync   ),
	.orgb   (rgb    )
);

//-------------------------------------------------------------------------------------------------

assign dramCk = 1'b0;
assign dramCe = 1'b0;
assign dramCs = 1'b1;
assign dramWe = 1'b1;
assign dramRas = 1'b1;
assign dramCas = 1'b1;

assign led = ~{ romS, casM };

//-------------------------------------------------------------------------------------------------
endmodule
//-------------------------------------------------------------------------------------------------
