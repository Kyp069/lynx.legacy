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
module psd
//-------------------------------------------------------------------------------------------------
(
	input  wire       clock50,

	output wire[ 1:0] sync,
	output wire[17:0] rgb,

	input  wire       ear,

	output wire       i2sCk,
	output wire       i2sWs,
	output wire       i2sQ,

	output wire       dramCk,
	output wire       dramCe,
	output wire       dramCs,
	output wire       dramWe,
	output wire       dramRas,
	output wire       dramCas,

	input  wire       spiCk,   // SPI_SCK
	input  wire       spiSs2,  // SPI_SS2
	input  wire       spiSs3,  // SPI_SS3
	input  wire       spiSsIo, // CONF_DATA0
	input  wire       spiMosi, // SPI_DI
	output wire       spiMiso, // SPI_DO

	output wire[ 2:0] led
);
//-------------------------------------------------------------------------------------------------

localparam confStr =
{
	"Lynx;;",
	"O23,Model,48K,96K,96K Scorpion;",
	"O4,CAS2 mode,Normal,Level 9;",
	"O5,Tape polarity,Normal,Inverted;",
	"F0,TZX,Load TZX;",
	"T1,Reset;",
	"V,V2.0;"
};

wire uiokCk;
wire uiokD;

wire[63:0] status;
wire[ 1:0] buttons;

wire[31:0] joystick0;
wire[31:0] joystick1;

wire novga;

user_io #(.STRLEN(130), .FEATURES(32'h2000), .SD_IMAGES(0)) user_io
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
	.buttons         (buttons),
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
	.joystick_0      (joystick0),
	.joystick_1      (joystick1),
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

wire       dioE;
wire[26:0] dioA;
wire[ 7:0] dioD;
wire       dioW;
wire[31:0] dioSz;

data_io	data_io
(
	.clk_sys       (clock  ),
	.SPI_SCK       (spiCk  ),
	.SPI_SS2       (spiSs2 ),
	.SPI_SS4       (1'b1   ),
	.SPI_DI        (spiMosi),
	.SPI_DO        (spiMiso),
	.clkref_n      (1'b0   ),
	.ioctl_download(dioE   ),
	.ioctl_addr    (dioA   ),
	.ioctl_din     (8'd0   ),
	.ioctl_dout    (dioD   ),
	.ioctl_wr      (dioW   ),
	.ioctl_upload  (),
	.ioctl_index   (),
	.ioctl_fileext (),
	.ioctl_filesize(dioSz  ),
	.QCSn          (1'b1),
	.QSCK          (1'b1),
	.QDAT          (4'hF),
	.hdd_clk       (1'b0),
	.hdd_cmd_req   (1'b0),
	.hdd_cdda_req  (1'b0),
	.hdd_dat_req   (1'b0),
	.hdd_cdda_wr   (),
	.hdd_status_wr (),
	.hdd_addr      (),
	.hdd_wr        (),
	.hdd_data_out  (),
	.hdd_data_in   (16'd0),
	.hdd_data_rd   (),
	.hdd_data_wr   (),
	.hdd0_ena      (),
	.hdd1_ena      ()
);

//-------------------------------------------------------------------------------------------------

wire      strb;
wire      make;
wire[7:0] code;

ps2k ps2k(clock50, uiokCk, uiokD, strb, make, code);

wire[7:0] col;
wire[3:0] row;

keyboard keyboard(clock50, strb, make, code, row, col);

reg F6 = 1'b1;
reg F7 = 1'b1;
reg F9 = 1'b1;
always @(posedge clock50) if(strb)
	case(code)
		8'h0B: F6 <= make;
		8'h83: F7 <= make;
		8'h01: F9 <= make;
	endcase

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

wire tzxQ;
reg  tzxM;
wire tzxS;
wire tzxLn;
wire tzxLs;
reg  tzxRs;
reg  tzxAck;
wire tzxReq;
wire tzxS48;
wire tzxBusy;
reg[7:0] tzxD;
reg[18:0] tzxA;

tzxplayer #(.TZX_MS(4000)) tzxplayer
(
	.clk         (clock  ),
	.ce          (pe04M  ),
	.restart_tape(tzxRs  ),
	.host_tap_in (tzxD   ),
	.tzx_req     (tzxReq ),
	.tzx_ack     (tzxAck ),
	.loop_start  (tzxLs  ),
	.loop_next   (tzxLn  ),
	.stop        (tzxS   ),
	.stop48k     (tzxS48 ),
	.cass_read   (tzxQ   ),
	.cass_motor  (tzxM   ),
	.cass_running(tzxBusy)
);

reg[18:0] tzxSz;
always @(posedge clock) if(dioE) tzxSz <= dioSz[18:0];

reg tzxReqd;
always @(posedge clock) tzxReqd <= tzxReq;

reg tzxReqp;
always @(posedge clock) tzxReqp <= tzxReq != tzxReqd;

always @(posedge clock) begin
	tzxRs <= 1'b0;
	if(!F6) begin
		tzxA <= 1'd0;
		tzxM <= 1'b1;
		tzxRs <= 1'b1;
		tzxAck <= 1'b1;
	end
	if(!F7 || tzxS || tzxS48 || tzxA == tzxSz) begin
		tzxM <= 1'b0;
		tzxAck <= 1'b0;
	end
	if(tzxReqp) begin
		tzxA <= tzxA+1'd1;
		tzxD <= ramQ;
		tzxAck <= tzxReq;
	end
end

wire[18:0] ramA = dioE ? dioA[18:0] : tzxA;
wire[ 7:0] ramQ;

ram #(512) ram(clock, ramA, dioD, ramQ, dioW);

//-------------------------------------------------------------------------------------------------

wire reset = power && F9 && !status[1] && !buttons[1] && !models;

wire hsync;
wire vsync;
wire r;
wire g;
wire b;

wire tape = tzxBusy ? tzxQ : (~ear ^ status[5]);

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

wire[17:0] irgb;

osd #(.OSD_COLOR(3'b010), .BIG_OSD(1)) osd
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
	.R_in   ({6{r}} ),
	.G_in   ({6{g}} ),
	.B_in   ({6{b}} ),
	.R_out  (irgb[17:12]),
	.G_out  (irgb[11: 6]),
	.B_out  (irgb[ 5: 0])
);

scandoubler scandoubler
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

assign led = ~{ tzxBusy, romS, casM };

//-------------------------------------------------------------------------------------------------
endmodule
//-------------------------------------------------------------------------------------------------
