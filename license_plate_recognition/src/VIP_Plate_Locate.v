//大磊FPGA图像处理
//QQ: 3183701261  
//车牌定位模块

`timescale 1ns/1ns
module VIP_Plate_Locate #(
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
	input		[7:0]		per_img_green,					//Prepared Image green data to be processed
	input		[7:0]		per_img_blue,					//Prepared Image blue data to be processed

	output   [9:0] 	max_line_left ,  
	output   [9:0] 	max_line_right,
	output   [9:0] 	max_line_up  ,  
	output   [9:0] 	max_line_down,
	
	output   [9:0] 	plate_boarder_up 	   ,  	//车牌位置
	output   [9:0] 	plate_boarder_down	, 
	output   [9:0] 	plate_boarder_left 	,
	output   [9:0] 	plate_boarder_right	 
);

//--------------------------------------
//灰度转换

wire 			post0_frame_vsync;   
wire 			post0_frame_href ;   
wire 			post0_frame_clken;    
wire [7:0]	post0_img_Y      ;   
wire [7:0]	post0_img_Cb     ;   
wire [7:0]	post0_img_Cr     ;   

VIP_RGB888_YCbCr444	u_VIP_RGB888_YCbCr444
(
	//global clock
	.clk					(clk),					
	.rst_n				(rst_n),				

	//Image data prepred to be processd
	.per_frame_vsync	(per_frame_vsync),		
	.per_frame_href	(per_frame_href),		
	.per_frame_clken	(per_frame_clken),		
	.per_img_red		(per_img_red),			
	.per_img_green		(per_img_green),		
	.per_img_blue		(per_img_blue),			
	
	//Image data has been processd
	.post_frame_vsync	(post0_frame_vsync),	
	.post_frame_href	(post0_frame_href),		
	.post_frame_clken	(post0_frame_clken),	
	.post_img_Y			(post0_img_Y ),			
	.post_img_Cb		(post0_img_Cb),			
	.post_img_Cr		(post0_img_Cr)			
);

//--------------------------------------
//VIP算法--二值化

wire			post1_frame_vsync;
wire			post1_frame_href ;
wire			post1_frame_clken;
wire	     	post1_img_Bit    ;

binarization u_binarization (
	.clk						(clk),
	.rst_n					(rst_n),

	//Image data prepred to be processd
	.pre_frame_vsync		(post0_frame_vsync),
	.pre_frame_hsync		(post0_frame_href),
	.pre_frame_de			(post0_frame_clken),
	.color					(post0_img_Cb),

	//Image data has been processd
	.post_frame_vsync		(post1_frame_vsync),
	.post_frame_hsync		(post1_frame_href),
	.post_frame_de			(post1_frame_clken),
	.monoc					(post1_img_Bit),
	.monoc_fall				(),

	//二值化阈值
	.binary_threshold		(8'd150)
);


//--------------------------------------
//VIP算法--腐蚀

wire			post2_frame_vsync;	
wire			post2_frame_href;	
wire			post2_frame_clken;	
wire			post2_img_Bit;		

VIP_Bit_Erosion_Detector
#(
	.IMG_HDISP	(IMG_HDISP),	//640*480
	.IMG_VDISP	(IMG_VDISP)
)
u_VIP_Bit_Erosion_Detector
(
	//global clock
	.clk						(clk),  				
	.rst_n					(rst_n),				

	//Image data prepred to be processd
	.per_frame_vsync		(post1_frame_vsync),	
	.per_frame_href		(post1_frame_href),		
	.per_frame_clken		(post1_frame_clken),	
	.per_img_Bit			(post1_img_Bit),		

	//Image data has been processd
	.post_frame_vsync		(post2_frame_vsync),	
	.post_frame_href		(post2_frame_href),		
	.post_frame_clken		(post2_frame_clken),	
	.post_img_Bit			(post2_img_Bit)			
);

//--------------------------------------
//VIP 算法--Sobel边缘检测

wire			post4_frame_vsync;	 
wire			post4_frame_href;	 
wire			post4_frame_clken;	 
wire			post4_img_Bit;		 

VIP_Sobel_Edge_Detector #(
	.IMG_HDISP	(IMG_HDISP),	 
	.IMG_VDISP	(IMG_VDISP)
) u_VIP_Sobel_Edge_Detector (
	.clk						(clk),  				
	.rst_n					(rst_n),				

	//Image data prepred to be processd
	.per_frame_vsync		(post2_frame_vsync),	
	.per_frame_href		(post2_frame_href),		
	.per_frame_clken		(post2_frame_clken),	
	.per_img_Y				({8{post2_img_Bit}}),			

	//Image data has been processd
	.post_frame_vsync		(post4_frame_vsync),	
	.post_frame_href		(post4_frame_href),		
	.post_frame_clken		(post4_frame_clken),	
	.post_img_Bit			(post4_img_Bit),		
	
	//User interface
	.Sobel_Threshold		(8'd60)					
);

//--------------------------------------
//VIP算法--投影前先进行线条的膨胀，防止角度偏移1到2个像素

wire			post5_frame_vsync;	
wire			post5_frame_href;	
wire			post5_frame_clken;	
wire			post5_img_Bit;	
	
VIP_Bit_Dilation_Detector
#(
	.IMG_HDISP	(IMG_HDISP),	//640*480
	.IMG_VDISP	(IMG_VDISP)
)
u_VIP_Bit_Dilation_Detector
(
	//global clock
	.clk						(clk),  				
	.rst_n					(rst_n),				

	//Image data prepred to be processd
	.per_frame_vsync		(post4_frame_vsync),	
	.per_frame_href		(post4_frame_href),		
	.per_frame_clken		(post4_frame_clken),	
	.per_img_Bit			(post4_img_Bit),		

	//Image data has been processd
	.post_frame_vsync		(post5_frame_vsync),	
	.post_frame_href		(post5_frame_href),		
	.post_frame_clken		(post5_frame_clken),	
	.post_img_Bit			(post5_img_Bit)			
);

//--------------------------------------
//VIP算法--对整帧图像进行竖直投影

//wire [9:0] 		max_line_left ;  
//wire [9:0] 		max_line_right;
	
VIP_vertical_projection
#(
	.IMG_HDISP	(IMG_HDISP),	//640*480
	.IMG_VDISP	(IMG_VDISP),
	
	.EDGE_THROD	(45)				//边缘阈值
)
u_VIP_vertical_projection
(
	//global clock
	.clk						(clk),  				
	.rst_n					(rst_n),				

	//Image data prepred to be processd
	.per_frame_vsync		(post5_frame_vsync),	
	.per_frame_href		(post5_frame_href),		
	.per_frame_clken		(post5_frame_clken),	
	.per_img_Bit			(post5_img_Bit),		

	.max_line_left			(max_line_left  ),  
	.max_line_right		(max_line_right ),
	.post_frame_vsync		(),
	.post_frame_href		(),
	.post_frame_clken		(),
	.post_img_Bit			(),                             
	.vertical_start		( 10'd0 ), 
	.vertical_end			(IMG_VDISP - 10'd1	)   
);

//--------------------------------------
//VIP算法--对整帧图像进行水平投影
//wire [9:0] 		max_line_up  ;  
//wire [9:0] 		max_line_down;
	
VIP_horizon_projection
#(
	.IMG_HDISP	(IMG_HDISP),	//640*480
	.IMG_VDISP	(IMG_VDISP),
	
	.EDGE_THROD	(100)			//边缘阈值
)
u_VIP_horizon_projection
(
	//global clock
	.clk						(clk),  				
	.rst_n					(rst_n),				

	//Image data prepred to be processd
	.per_frame_vsync		(post5_frame_vsync),	
	.per_frame_href		(post5_frame_href),		
	.per_frame_clken		(post5_frame_clken),	
	.per_img_Bit			(post5_img_Bit),		

	.max_line_up  			(max_line_up  ),  
	.max_line_down			(max_line_down),
	.post_frame_vsync		(),
	.post_frame_href		(),
	.post_frame_clken		(),
	.post_img_Bit			(),                             
	.horizon_start			( 10'd0 ), 
	.horizon_end			(IMG_HDISP - 10'd1)   
);

//-------------------------------------
//修正车牌的边界，使其只包含字符区域

//wire [9:0] 	plate_boarder_up 		;  	//调整后的边框
//wire [9:0] 	plate_boarder_down	; 
//wire [9:0] 	plate_boarder_left 	;
//wire [9:0] 	plate_boarder_right	;

plate_boarder_adjust u_plate_boarder_adjust(
	//global clock
	.clk						(clk),  				
	.rst_n					(rst_n),				

	//Image data prepred to be processd
	.per_frame_vsync		(post5_frame_vsync),	

	.max_line_up  			(max_line_up  ),  
	.max_line_down			(max_line_down),
	.max_line_left 		(max_line_left 	),  
	.max_line_right		(max_line_right	),
	
   .plate_boarder_up		(plate_boarder_up 	),
   .plate_boarder_down	(plate_boarder_down	),
   .plate_boarder_left	(plate_boarder_left ),
   .plate_boarder_right	(plate_boarder_right),

	.plate_exist_flag	    ()	
);

endmodule
