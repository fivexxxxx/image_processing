//大磊FPGA图像处理
//QQ: 3183701261  
//车牌字符分割模块

`timescale 1ns/1ns
module VIP_Char_Divide #(
	parameter	[9:0]	IMG_HDISP = 10'd640,	//640*480
	parameter	[9:0]	IMG_VDISP = 10'd480
)
(
	//global clock
	input					clk,  							//cmos video pixel clock
	input					rst_n,							//global reset
			
	//Image data prepred to be processd			
	input					per_frame_vsync,				//Prepared Image data vsync valid signal
	input					per_frame_href,				//Prepared Image data href vaild  signal
	input					per_frame_clken,				//Prepared Image data output/capture enable clock
	input		[7:0]		per_img_red,					//Prepared Image red data to be processed

	output				post_frame_vsync,				//Processed Image data vsync valid signal
	output				post_frame_href,				//Processed Image data href vaild  signal
	output				post_frame_clken,				//Processed Image data output/capture enable clock
	output				post_img_Bit, 					//Processed Image Bit flag outout(1: Value, 0:inValid)

	input    [9:0] 	plate_boarder_up 	   ,  	//车牌位置
	input    [9:0] 	plate_boarder_down	, 
	input    [9:0] 	plate_boarder_left 	,
	input    [9:0] 	plate_boarder_right	,
	
	output   [20:0] 	char_boarder[7:0],
   output   [9:0] 	char_top ,
   output   [9:0] 	char_down 	
);

//--------------------------------------
//VIP算法--对字符区域进行二值化

wire			post8_frame_vsync;
wire			post8_frame_href ;
wire			post8_frame_clken;
wire	     	post8_img_Bit    ;

binarization_char 
#(
	.IMG_HDISP	(IMG_HDISP),	//640*480
	.IMG_VDISP	(IMG_VDISP)
)
u_binarization_char (
	.clk							(clk),  				
	.rst_n						(rst_n),				

	//Image data prepred to be processd
	.per_frame_vsync			(per_frame_vsync),		
	.per_frame_href			(per_frame_href),		
	.per_frame_clken			(per_frame_clken),		
	.per_img_Y					(per_img_red),			
    
	//Image data has been processd
	.post_frame_vsync			(post8_frame_vsync),	
	.post_frame_href			(post8_frame_href),		
	.post_frame_clken			(post8_frame_clken),	
	.post_img_Bit				(post8_img_Bit),		
		
	//二值化阈值 	
	.Binary_Threshold			(8'd128),

   .plate_boarder_up 		(plate_boarder_up 	),
   .plate_boarder_down		(plate_boarder_down	),

   .plate_boarder_left 		(plate_boarder_left ),
   .plate_boarder_right		(plate_boarder_right) 
);

//--------------------------------------
//VIP算法--腐蚀

wire			post9_frame_vsync;	
wire			post9_frame_href;	
wire			post9_frame_clken;	
wire			post9_img_Bit;		

VIP_Bit_Erosion_Detector
#(
	.IMG_HDISP	(IMG_HDISP),	//640*480
	.IMG_VDISP	(IMG_VDISP)
)
u_VIP_Bit_Erosion_Detector_red
(
	//global clock
	.clk						(clk),  				
	.rst_n					(rst_n),				

	//Image data prepred to be processd
	.per_frame_vsync		(post8_frame_vsync),	
	.per_frame_href		(post8_frame_href),		
	.per_frame_clken		(post8_frame_clken),	
	.per_img_Bit			(post8_img_Bit),		

	//Image data has been processd
	.post_frame_vsync		(post9_frame_vsync),	
	.post_frame_href		(post9_frame_href),		
	.post_frame_clken		(post9_frame_clken),	
	.post_img_Bit			(post9_img_Bit)			
);

//--------------------------------------
//VIP算法--膨胀

wire			post10_frame_vsync;	
wire			post10_frame_href;	
wire			post10_frame_clken;	
wire			post10_img_Bit;	
	
VIP_Bit_Dilation_Detector
#(
	.IMG_HDISP	(IMG_HDISP),	//640*480
	.IMG_VDISP	(IMG_VDISP)
)
u_VIP_Bit_Dilation_Detector_red
(
	//global clock
	.clk						(clk),  				
	.rst_n					(rst_n),				

	//Image data prepred to be processd
	.per_frame_vsync		(post9_frame_vsync),	
	.per_frame_href		(post9_frame_href),		
	.per_frame_clken		(post9_frame_clken),	
	.per_img_Bit			(post9_img_Bit),		

	//Image data has been processd
	.post_frame_vsync		(post10_frame_vsync),	
	.post_frame_href		(post10_frame_href),		
	.post_frame_clken		(post10_frame_clken),	
	.post_img_Bit			(post10_img_Bit)			
);

//--------------------------------------
//VIP算法--字符区域进行竖直投影

//wire [20:0] 	char_boarder[7:0];
	
VIP_vertical_projection_char
#(
	.IMG_HDISP	(IMG_HDISP),	//640*480
	.IMG_VDISP	(IMG_VDISP)
)
u_VIP_vertical_projection_char
(
	//global clock
	.clk						(clk),  				
	.rst_n					(rst_n),				

	//Image data prepred to be processd
	.per_frame_vsync		(post10_frame_vsync	),	
	.per_frame_href		(post10_frame_href	),		
	.per_frame_clken		(post10_frame_clken	),	
	.per_img_Bit			(post10_img_Bit		),		

	//Image data has been processd
	.post_frame_vsync		(post_frame_vsync	),	
	.post_frame_href		(post_frame_href	),		
	.post_frame_clken		(post_frame_clken	),	
	.post_img_Bit			(post_img_Bit		),

	.char_boarder			(char_boarder),
	
	.vertical_start		(10'd0), 							//车牌范围以外的其他行，已经在二值化的时候被过滤掉了
	.vertical_end			(IMG_VDISP - 10'd1),
	
   .plate_boarder_left	(plate_boarder_left ),  //车牌横向坐标，用于排除第一个汉字为左右结构时，导致识别成两个字符
   .plate_boarder_right	(plate_boarder_right) 	
);

//--------------------------------------
//VIP算法--字符区域进行水平投影

//wire [9:0] 	char_top  ;
//wire [9:0] 	char_down;
	
VIP_horizon_projection_char
#(
	.IMG_HDISP	(IMG_HDISP),	//640*480
	.IMG_VDISP	(IMG_VDISP),
	
	.EDGE_THROD	(14)			   //像素变化超过7*2次，表示到达边界位置
)
u_VIP_horizon_projection_char
(
	//global clock
	.clk						(clk),  				
	.rst_n					(rst_n),				

	//Image data prepred to be processd
	.per_frame_vsync		(post10_frame_vsync	),	
	.per_frame_href		(post10_frame_href	),		
	.per_frame_clken		(post10_frame_clken	),	
	.per_img_Bit			(post10_img_Bit		),			

	.char_top 				(char_top ),
	.char_down				(char_down),
	.post_frame_vsync		(),
	.post_frame_href		(),
	.post_frame_clken		(),
	.post_img_Bit			(),                             
	.horizon_start			(10'd0), 								//车牌范围以外的其他列，已经在二值化的时候被过滤掉了
	.horizon_end			(IMG_HDISP - 10'd1)
);
 
endmodule 