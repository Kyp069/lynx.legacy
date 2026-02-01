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
module np1
//-------------------------------------------------------------------------------------------------
(
	input  wire       clock50,

	output wire[ 1:0] sync,
	output wire[17:0] rgb,

	input  wire       ear,
	output wire[ 1:0] dsg,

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

	output wire       sramUb,
	output wire       sramLb,
	output wire       sramOe,
	output wire       sramWe,
	inout  wire[15:8] sramDQ,
	output wire[20:0] sramA,

	output wire       led,
	output wire       stm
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
	"O6,Side,Normal,Inverted;",
	"O7,Layout,Normal,Inverted;",
	"F0,TZX,Load TZX;",
	"S0,LDFDSK,Load Disk;",
	"T1,Reset;",
	"V,V2.0;"
};

wire uiokCk;
wire uiokD;

wire       sdRd;
wire       sdWr;
wire       sdAck;
wire[31:0] sdLba;
wire[ 8:0] sdA;
wire[ 7:0] sdD;
wire[ 7:0] sdQ;
wire       sdW;

wire       imgM;
wire[63:0] imgSz;

wire[63:0] status;

wire novga;

user_io #(.STRLEN(200), .SD_IMAGES(1)) user_io
(
	.conf_str        (confStr),
	.conf_addr       (       ),
	.conf_chr        (8'd0   ),
	.clk_sys         (clock50),
	.clk_sd          (clock  ),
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
	.sd_rd           (sdRd   ),
	.sd_wr           (sdWr   ),
	.sd_ack          (sdAck  ),
	.sd_ack_conf     (),
	.sd_ack_x        (),
	.sd_lba          (sdLba  ),
    .sd_conf         (),
	.sd_sdhc         (),
	.sd_buff_addr    (sdA    ),
	.sd_din          (sdD    ),
	.sd_din_strobe   (sdW    ),
	.sd_dout         (sdQ    ),
	.sd_dout_strobe  (),
	.img_mounted     (imgM   ),
	.img_size        (imgSz  ),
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
	.SPI_SS4       (spiSs4 ),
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

reg[4:0] reg58;
wire wr58 = !iorq && m1 && a[6:0] == 7'h58;
always @(posedge clock, negedge reset) if(!reset) reg58 <= 1'd0; else if(pe04M) if(wr58) reg58 <= q[4:0];

reg imgMp;
always @(posedge clock) imgMp <= imgM;

reg fdcDisk;
always @(posedge clock) if(imgM && !imgMp) fdcDisk <= |imgSz;

reg fdcWp;
always @(posedge clock, negedge reset) if(!reset) fdcWp <= 1'b0; else if(ne04M) fdcWp <= fdcW;

reg[2:0] fdcWc;
always @(posedge clock, negedge reset)
	if(!reset) fdcWc <= 3'b100;
	 else if(ne04M)
	 	if(fdcW && !fdcWp) fdcWc <= 1'd0;
	 	else if(!fdcWc[2]) fdcWc <= fdcWc+1'd1;

wire      fdcR = !iorq && m1 && a[6:2] == 5'b10100;
wire      fdcW = !iorq && m1 && a[6:2] == 5'b10101;
wire[1:0] fdcA = a[1:0];
wire[7:0] fdcD = q;
wire[7:0] fdcQ;
wire      fdcSel = !reg58[3] && reg58[1:0] == 0;
wire      fdcRdy = fdcSel && fdcDisk;
wire      fdcSide = reg58[2] ^ status[6];
wire      fdcBusy;
wire      fdcPrep;

wire[31:0] debug;

wd17xx #(.MODEL(3), .CLK_EN(1000)) wd1793
(
	.clk_sys            (clock  ), // input  wire       // sys clock
	.ce                 (pe01M  ), // input  wire       // ce at CPU clock rate
	.reset              (~reset ), // input  wire       // async reset
	.io_en              (1'b1   ), // input  wire
	.rd                 (fdcR   ), // input  wire       // i/o read
	.wr                 (&fdcWc[1:0]), // input  wire       // i/o write
	.addr               (fdcA   ), // input  wire[ 1:0] // i/o port addr
	.din                (fdcD   ), // input  wire[ 7:0] // i/o data in
	.dout               (fdcQ   ), // output wire[ 7:0] // i/o data out
	.drq                (       ), // output wire       // DMA request
	.intrq              (       ), // output wire
	.busy               (fdcBusy), // output wire
	.wp                 (1'b0   ), // input  wire       // write protect
	.size_code          (3'd4   ), // input  wire[ 2:0]
	.layout             (status[7]), // input  wire     // 0 = Track-Side-Sector, 1 - Side-Track-Sector
	.side               (fdcSide), // input  wire
	.ready              (fdcRdy ), // input  wire
	.ready_n            (       ), // output wire
	.prepare            (fdcPrep), // output wire
	.disk_change_n      (       ), // output wire
	.disk_change_reset_n(1'b1   ), // input  wire
	.sd_rd              (sdRd   ), // output reg 
	.sd_wr              (sdWr   ), // output reg 
	.sd_ack             (sdAck  ), // input  wire
	.sd_lba             (sdLba  ), // output wire[31:0]
	.sd_buff_addr       (sdA    ), // input  wire[ 8:0]
	.sd_buff_din        (sdD    ), // output wire[ 7:0]
	.sd_buff_dout       (sdQ    ), // input  wire[ 7:0]
	.sd_buff_wr         (sdW    ), // input  wire
	.img_mounted        (imgM   ), // input  wire          // signaling that new image has been mounted
	.img_size           (imgSz[20:0]), // input  wire[19:0] // size of image in bytes. 1MB MAX!
	.debug              (debug  )
);

wire[3:0] dbgde, dbgpix;
digit2 #(40, 100) dbg0(clock, pe06M, hsync, vsync, debug[ 7: 0], dbgpix[0], dbgde[0]);

wire dbg1de, dbg1pix;
digit2 #(40, 110) dbg1(clock, pe06M, hsync, vsync, debug[15: 8], dbgpix[1], dbgde[1]);

wire dbg21de, dbg2pix;
digit2 #(40, 120) dbg2(clock, pe06M, hsync, vsync, debug[23:16], dbgpix[2], dbgde[2]);

wire dbg3de, dbg3pix;
digit2 #(40, 130) dbg3(clock, pe06M, hsync, vsync, debug[31:24], dbgpix[3], dbgde[3]);

//-------------------------------------------------------------------------------------------------

wire      strb;
wire      make;
wire[7:0] code;

ps2k ps2k(clock50, uiokCk, uiokD, strb, make, code);

wire[7:0] key;
wire[3:0] row = a[11:8];

keyboard keyboard(clock50, strb, make, code, row, key);

//reg F6 = 1'b1;
//reg F7 = 1'b1;
reg F9 = 1'b1;
always @(posedge clock50) if(strb)
	case(code)
	//	8'h0B: F6 <= make;
	//	8'h83: F7 <= make;
		8'h01: F9 <= make;
	endcase

//-------------------------------------------------------------------------------------------------

wire[3:2] model = status[3:2];

reg[3:2] modelp;
always @(posedge clock50) modelp <= model;

reg models;
always @(posedge clock50) models <= model != modelp;

//wire ramX = model != 2'd0;
//wire romS = model == 2'd2;
//wire casM = status[4];

//-------------------------------------------------------------------------------------------------

wire clock; // 24 MHz
wire power;

pll pll(clock50, clock, power);

reg[5:0] ce6 = 0;
always @(negedge clock) ce6 <= ce6+1'd1;

wire pe12M =  ce6[0];
wire pe06M = ~ce6[0] &  ce6[1];
wire peM75 = ~ce6[0] & ~ce6[1] & ~ce6[2] & ~ce6[3] &  ce6[4];

reg[2:0] ce4 = 0;
always @(negedge clock) if(pe04M) ce4 <= 1'd0; else ce4 <= ce4+1'd1;

wire ne04M = ce4 == 2;
wire pe04M = ce4 == 5;

reg[4:0] ce1 = 0;
always @(negedge clock) if(pe01M) ce1 <= 1'd0; else ce1 <= ce1+1'd1;

//wire ne01M = ce1 == 11;
wire pe01M = ce1 == 23;

//-------------------------------------------------------------------------------------------------

wire[9:0] sound;

dsg #(.MSBI(9)) dsg1(clock, reset, sound, dsg[1]);
dsg #(.MSBI(9)) dsg0(clock, reset, sound, dsg[0]);

i2s i2s(clock50, i2sCk, i2sWs, i2sQ, { 1'd0, sound, 5'd0 }, { 1'd0, sound, 5'd0 });

//-------------------------------------------------------------------------------------------------

wire[7:0] joystick0;
wire[7:0] joystick1;

joystick joystick(clock50, joyCk, joyLd, joyS, joyQ, joystick0, joystick1);

//-------------------------------------------------------------------------------------------------

wire tzxQ = 0;
wire tzxBusy = 0;

assign sramUb = 1'b1;
assign sramLb = 1'b1;
assign sramOe = 1'b1;
assign sramWe = 1'b1;
assign sramDQ = 8'bz;
assign sramA = 20'd0;

//-------------------------------------------------------------------------------------------------

wire       reset = power && F9 && !status[1] && !models;
wire       iorq;
wire       m1;
wire       rd;
wire       wr;
wire[15:0] a;
wire[ 7:0] d = !iorq && a[6:3] == 4'hA ? fdcQ : 8'hFF;
wire[ 7:0] q;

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
	.ramX   (1'b1), // ramX   ),
	.romS   (1'b0), // romS   ),
	.casM   (1'b0), // casM   ),
	.clock  (clock  ),
	.pe06M  (pe06M  ),
	.peM75  (peM75  ),
	.pe04M  (pe04M  ),
	.ne04M  (ne04M  ),
	.reset  (reset  ),
	.iorq   (iorq   ),
	.mreq   (       ),
	.m1     (m1     ),
	.rd     (rd     ),
	.wr     (wr     ),
	.a      (a      ),
	.d      (d      ),
	.q      (q      ),
	.hsync  (hsync  ),
	.vsync  (vsync  ),
	.r      (r      ),
	.g      (g      ),
	.b      (b      ),
	.tape   (tape   ),
	.sound  (sound  ),
	.key    (key    ),
	.joy0   (joy0   ),
	.joy1   (joy1   )
);

//-------------------------------------------------------------------------------------------------

wire[17:0] irgb = |dbgde ? {18{ |dbgpix }} : { {6{r}}, {6{g}}, {6{b}} };
wire[17:0] orgb;

osd #(.OSD_COLOR(3'b010)) osd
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
	.R_in   (irgb[17:12]),
	.G_in   (irgb[11: 6]),
	.B_in   (irgb[ 5: 0]),
	.R_out  (orgb[17:12]),
	.G_out  (orgb[11: 6]),
	.B_out  (orgb[ 5: 0])
);

scandoubler scandoubler
(
	.clock  (clock  ),
	.enable (~novga ),
	.ice    (pe06M  ),
	.isync  ({ vsync, hsync }),
	.irgb   (orgb   ),
	.oce    (pe12M  ),
	.osync  (sync   ),
	.orgb   (rgb    )
);

//-------------------------------------------------------------------------------------------------

assign led = !(tzxBusy || fdcBusy || fdcPrep);
assign stm = 1'b0;

//-------------------------------------------------------------------------------------------------
endmodule
//-------------------------------------------------------------------------------------------------
