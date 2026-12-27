`timescale 1ns/1ns
module bmp_sim_VIP_rbg2YCbcr_projection_tb();

integer	iBmpFileId		;
integer	oTxtFileId		;
integer	iIndex=0		;
integer	pixel_index	=0	;

integer	iCode			;
integer	iBmpWidth		;
integer	iBmpHight		;
integer	iBmpSize		;
integer	iDataStartIndex	;

reg	[7:0]			rBmpData[0:2000000]					;
reg	[31:0]			rBmpWord							;
reg	[7:0]			pixel_data							;				
reg					clk									;
reg					rst_n								;
reg [ 7:0] 			vip_pixel_data   [0:921600]			;     //640x480x3 原图画框用

initial	begin

iBmpFileId	=	$fopen("E:\\2027code\\FPGA\\ImageProcess\\9\\sim\\4.bmp","rb");

iCode	=$fread(rBmpData,iBmpFileId);
iBmpWidth	={rBmpData[21],rBmpData[20],rBmpData[19],rBmpData[18]};
iBmpHight	={rBmpData[25],rBmpData[24],rBmpData[23],rBmpData[22]};
iBmpSize	={rBmpData[5],rBmpData[4],rBmpData[3],rBmpData[2]};
iDataStartIndex	={rBmpData[13],rBmpData[12],rBmpData[11],rBmpData[10]};

$fclose(iBmpFileId);

//延迟13ms*4，等待第一帧VIP处理结束
#53000000;
end

initial	begin
	clk	=	1			;
	rst_n	=	0		;
	#110	
	rst_n	=	1		;
end

always	#10	clk	=~clk	;

always@(posedge	clk	or	negedge	rst_n)	begin
	if(!rst_n)	begin
		pixel_data	<=	8'd0	;
		pixel_index	<=	0		;
	end
	else	begin
		pixel_data	<=	rBmpData[pixel_index]	;
		pixel_index	<=	pixel_index+1;
	end
	
end

///产生摄像头时序
wire				cmos_vsync			;
reg					cmos_href			;
wire				cmos_clken			;
reg	[23:0]			cmos_data			;
reg					cmos_clken_r		;
reg	[31:0]			cmos_index			;

parameter	[10:0]	IMG_HDISP	=	11'd640	;
parameter	[10:0]	IMG_VDISP	=	11'd480	;

localparam	H_SYNC	=	11'd5		;
localparam	H_BACK	=	11'd5		;
localparam	H_DISP	=	IMG_HDISP	;
localparam	H_FRONT	=	11'd5		;
localparam	H_TOTAL	=	H_SYNC	+H_BACK	+H_DISP	+H_FRONT	;

localparam	V_SYNC	=	11'd1		;
localparam	V_BACK	=	11'd0		;
localparam	V_DISP	=	IMG_VDISP	;
localparam	V_FRONT	=	11'd1		;
localparam	V_TOTAL	=	V_SYNC	+V_BACK	+V_DISP	+V_FRONT	;

//模拟OV7725/5640驱动模块 输出使能


//时序逻辑
always @(posedge	clk	or	negedge	rst_n)	begin
	if(!rst_n)	begin
		cmos_clken_r	<=	0;
	end
	else begin
		cmos_clken_r	<=	~cmos_clken_r	;
	end
end
//水平计数器
reg	[10:0]			hcnt			;

//时序逻辑
always @(posedge	clk	or	negedge	rst_n)	begin
	if(!rst_n)	begin
		hcnt	<=	11'd0	;
	end
	else if(cmos_clken_r)begin
		hcnt	<=	(hcnt	<	H_TOTAL-1'b1)?hcnt+1'b1:11'd0	;
	end
end

//竖直计数器
reg	[10:0]			vcnt			;

//时序逻辑
always @(posedge	clk	or	negedge	rst_n)	begin
	if(!rst_n)	begin
		vcnt	<=	11'd0	;
	end
	else if(cmos_clken_r)begin
		if(hcnt==H_TOTAL-1'b1)
			vcnt	<=	(vcnt	<	V_TOTAL-1'b1)?vcnt+1'b1:11'd0	;
		else
			vcnt	<=	vcnt	;
	end
end

//场同步
reg					cmos_vsync_r			;

always @(posedge	clk	or	negedge	rst_n)	begin
	if(!rst_n)	begin
		cmos_vsync_r<=1'b0	;
	end
	else begin
		if(vcnt	<=	V_SYNC-1'b1)
			cmos_vsync_r<=1'b0	;
		else
			cmos_vsync_r<=1'b1	;
	end
end
assign	cmos_vsync	=	cmos_vsync_r	;

//行有效
wire	frame_valid_ahead=(vcnt>=V_SYNC+V_BACK	&& vcnt<V_SYNC+V_BACK+V_DISP
							&&	hcnt	>=H_SYNC+H_BACK	&&	hcnt<H_SYNC+H_BACK+H_DISP)
							?1'b1:1'b0;
							
reg					cmos_href_r			;


//时序逻辑
always @(posedge	clk	or	negedge	rst_n)	begin
	if(!rst_n)	begin
		cmos_href_r	<=0;
	end
	else begin
		if(frame_valid_ahead)
			cmos_href_r	<=	1;
		else
			cmos_href_r	<=	0;
	end
end

always @(posedge	clk	or	negedge	rst_n)	begin
	if(!rst_n)	begin
		cmos_href	<=0;
	end
	else begin		
		cmos_href	<=	cmos_href_r;		
	end
end
assign	cmos_clken	=	cmos_href&	cmos_clken_r;

///从数组中以视频格式输出 像素数据
wire	[10:0]				x_pos			;
wire	[10:0]				y_pos			;

assign	x_pos	=frame_valid_ahead?(hcnt-(H_SYNC+H_BACK)):0;
assign	y_pos	=frame_valid_ahead?(vcnt-(V_SYNC+V_BACK)):0;


//时序逻辑
always @(posedge	clk	or	negedge	rst_n)	begin
	if(!rst_n)	begin
		cmos_index	<=	0;
		cmos_data	<=	24'd0;
	end
	else begin
		cmos_index	<=	y_pos*1920+x_pos*3+54	;
		cmos_data	<=	{rBmpData[cmos_index],rBmpData[cmos_index+1],rBmpData[cmos_index+2]};
	end
end

//VIP算法---彩色转灰度
wire				per_frame_vsync	=	cmos_vsync			;
wire				per_frame_href	=	cmos_href			;	
wire				per_frame_clken	=	cmos_clken			;	
wire		[7:0]	per_img_red		=	cmos_data	[7:0]	;	
wire		[7:0]	per_img_green	=	cmos_data	[15:8]	;	
wire		[7:0]	per_img_blue	=	cmos_data	[23:16]	;	
wire				rec_frame_vsync		;
wire				rec_frame_href		;
wire				rec_frame_clken		;
wire		[23:0]	rec_frame_data		;

plate_recognition	u_plate_recognition
(
	.clk				(clk				),
	.rst_n				(rst_n				),

	.cmos_frame_vsync	(cmos_vsync			),
	.cmos_frame_href	(cmos_href			),
	.cmos_frame_clken	(cmos_clken			),
	.cmos_frame_data	({per_img_red,per_img_green,per_img_blue}),

	.post_frame_vsync	(rec_frame_vsync	),
	.post_frame_clken	(rec_frame_clken	),
	.post_frame_href	(rec_frame_href		),
	.post_frame_data	(rec_frame_data		)
);

always @(posedge clk) begin
	if(u_plate_recognition.match_valid) begin
		$display("char_index = %0d, %0d, %0d, %0d, %0d, %0d, %0d, %0d",
			u_plate_recognition.char_index[0],
			u_plate_recognition.char_index[1],
			u_plate_recognition.char_index[2],
			u_plate_recognition.char_index[3],
			u_plate_recognition.char_index[4],
			u_plate_recognition.char_index[5],
			u_plate_recognition.char_index[6],
			u_plate_recognition.char_index[7]);
	end
end
reg					rec_frame4_en = 1'b0;
reg					rec_frame4_done = 1'b0;
reg					rec_vsync_d = 1'b0;
reg		[7:0]		gui_bmp_data [0:640*480*3-1];
integer				gui_pix_cnt = 0;
integer				gui_bmp_id;
integer				gui_i;

always @(posedge clk) begin
	rec_vsync_d <= rec_frame_vsync;
	if(!rec_frame4_en && !rec_frame4_done && ($time > 64'd30000000) && !rec_vsync_d && rec_frame_vsync) begin
		rec_frame4_en <= 1'b1;
		gui_pix_cnt   <= 0;
	end

	if(rec_frame4_en && !rec_frame4_done) begin
		if(rec_frame_clken && (gui_pix_cnt < 640*480*3)) begin
			gui_bmp_data[gui_pix_cnt + 0] <= rec_frame_data[7:0];   // B
			gui_bmp_data[gui_pix_cnt + 1] <= rec_frame_data[15:8];  // G
			gui_bmp_data[gui_pix_cnt + 2] <= rec_frame_data[23:16]; // R
			gui_pix_cnt <= gui_pix_cnt + 3;
		end
		else if(gui_pix_cnt >= 640*480*3) begin
			rec_frame4_done <= 1'b1;
			gui_bmp_id = $fopen("out_pic_gui.bmp", "wb");
			for(gui_i = 0; gui_i < 54; gui_i = gui_i + 1)
				$fwrite(gui_bmp_id, "%c", rBmpData[gui_i]);
			for(gui_i = 0; gui_i < 640*480*3; gui_i = gui_i + 1)
				$fwrite(gui_bmp_id, "%c", gui_bmp_data[gui_i]);
			$fclose(gui_bmp_id);
			$display("Saved out_pic_gui.bmp at time %0t", $time);
		end
	end
end
endmodule