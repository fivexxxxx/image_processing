`timescale 1ns / 1ps
//****************************************Copyright (c)***********************************//
// Descriptions:        LCD显示模块
//                      LCD分辨率640*480
//****************************************************************************************//

//下面完成原图中，只保留矩形框内的车牌
module lcd_display(
    input             	lcd_clk,                  	//lcd驱动时钟
    input             	sys_rst_n,                	//复位信号
		
    input      	[9:0] 	pixel_xpos,               	//像素点横坐标
    input      	[9:0] 	pixel_ypos,               	//像素点纵坐标   
    
    output  	[3:0]   VGA_R,
    output  	[3:0]   VGA_G,
    output  	[3:0]   VGA_B ,
    
    input     	[9:0]  	left_pos  ,            		
    input     	[9:0]  	right_pos ,

    input     	[9:0]  	up_pos ,  	
    input     	[9:0]  	down_pos     
    );    

//parameter define  
parameter  H_LCD_DISP = 11'd640;                //LCD分辨率--行
parameter  V_LCD_DISP = 11'd480;                //LCD分辨率--行

localparam BLACK  = 16'b00000_000000_00000;     //RGB565 
localparam WHITE  = 16'b11111_111111_11111;     //RGB565 
localparam RED    = 16'b11111_000000_00000;     //RGB565 
localparam BLUE   = 16'b00000_000000_11111;     //RGB565 
localparam GREEN  = 16'b00000_111111_00000;     //RGB565 
localparam GRAY   = 16'b11000_110000_11000;     //RGB565 

reg rect_in;    
reg rect_out; 

//填充
assign VGA_R = (~rect_in) ? 4'b1111 :(rect_out) ? 4'b0110 : 4'b1010;//pixel_red;
assign VGA_G = (~rect_in) ? 4'b1111 :(rect_out) ? 4'b0110 : 4'b1010;//pixel_green;
assign VGA_B = (~rect_in) ? 4'b1111 :(rect_out) ? 4'b0110 : 4'b1010;//pixel_blue; 

//判断坐标是否落在矩形方框边界上

always @(posedge lcd_clk or negedge sys_rst_n) begin
    if(!sys_rst_n) begin	//初始化
			rect_in  <= 0;
			rect_out <= 0;
		end
    else begin

			//判断是否框内
			//添加矩形内部判断
			if((pixel_xpos >  left_pos) && (pixel_xpos < right_pos) && (pixel_ypos >  up_pos  ) && (pixel_ypos < down_pos))  
				rect_in <= 1;    
			else  
				rect_in <= 0;
			//添加屏幕判断
			if((pixel_xpos > H_LCD_DISP) || (pixel_xpos < 0) ||(pixel_ypos > V_LCD_DISP)|| (pixel_ypos < 0))  
				rect_out <= 1;    
			else  
				rect_out <= 0;

    end 
end 

endmodule





//下面完成原图中，填充矩形框
/*
module lcd_display(
    input             	lcd_clk,                  	//lcd驱动时钟
    input             	sys_rst_n,                	//复位信号
		
    input      	[9:0] 	pixel_xpos,               	//像素点横坐标
    input      	[9:0] 	pixel_ypos,               	//像素点纵坐标   
    
    output  	[3:0]   VGA_R,
    output  	[3:0]   VGA_G,
    output  	[3:0]   VGA_B ,
    
    input     	[9:0]  	left_pos  ,            		
    input     	[9:0]  	right_pos ,

    input     	[9:0]  	up_pos ,  	
    input     	[9:0]  	down_pos     
    );    

//parameter define  
parameter  H_LCD_DISP = 11'd640;                //LCD分辨率--行
parameter  V_LCD_DISP = 11'd480;                //LCD分辨率--行

localparam BLACK  = 16'b00000_000000_00000;     //RGB565 
localparam WHITE  = 16'b11111_111111_11111;     //RGB565 
localparam RED    = 16'b11111_000000_00000;     //RGB565 
localparam BLUE   = 16'b00000_000000_11111;     //RGB565 
localparam GREEN  = 16'b00000_111111_00000;     //RGB565 
localparam GRAY   = 16'b11000_110000_11000;     //RGB565 

reg border_flag;
reg rect_flag;  	//填充框用
//画框
 
//assign VGA_R = (border_flag) ? 4'b1111 : 4'b0000;
//assign VGA_G = (border_flag) ? 4'b1111 : 4'b0000;
//assign VGA_B = (border_flag) ? 4'b1111 : 4'b0000; 

//填充
assign VGA_R = (rect_flag) ? 4'b1111 : 4'b0000;
assign VGA_G = (rect_flag) ? 4'b1111 : 4'b0000; 
assign VGA_B = (rect_flag) ? 4'b1111 : 4'b0000;

//判断坐标是否落在矩形方框边界上

always @(posedge lcd_clk or negedge sys_rst_n) begin
    if(!sys_rst_n) begin	//初始化
			border_flag <= 0;
			rect_flag   <= 0;
		end
    else begin

            //判断上下边界
            if((pixel_xpos >  left_pos) && (pixel_xpos < right_pos) && ((pixel_ypos == up_pos) ||(pixel_ypos == down_pos)) )  
				border_flag <= 1;
           //判断左右边界
            else if((pixel_ypos > up_pos) && (pixel_ypos < down_pos) && ((pixel_xpos == left_pos) ||(pixel_xpos == right_pos)) )     
				border_flag <= 1;
            else 
                border_flag <= 0;
			//判断是否框内
			//添加矩形内部判断
			if((pixel_xpos >  left_pos) && (pixel_xpos < right_pos) && (pixel_ypos >  up_pos  ) && (pixel_ypos < down_pos))  
				rect_flag <= 1;    
			else  
				rect_flag <= 0;

    end 
end 

endmodule
*/

//下面完成原图中，绘制矩形框
/*
module lcd_display(
    input             	lcd_clk,                  	//lcd驱动时钟
    input             	sys_rst_n,                	//复位信号
		
    input      	[9:0] 	pixel_xpos,               	//像素点横坐标
    input      	[9:0] 	pixel_ypos,               	//像素点纵坐标   
    
    output  	[3:0]   VGA_R,
    output  	[3:0]   VGA_G,
    output  	[3:0]   VGA_B ,
    
    input     	[9:0]  	left_pos  ,            		
    input     	[9:0]  	right_pos ,

    input     	[9:0]  	up_pos ,  	
    input     	[9:0]  	down_pos     
    );    

//parameter define  
parameter  H_LCD_DISP = 11'd640;                //LCD分辨率--行
parameter  V_LCD_DISP = 11'd480;                //LCD分辨率--行

localparam BLACK  = 16'b00000_000000_00000;     //RGB565 
localparam WHITE  = 16'b11111_111111_11111;     //RGB565 
localparam RED    = 16'b11111_000000_00000;     //RGB565 
localparam BLUE   = 16'b00000_000000_11111;     //RGB565 
localparam GREEN  = 16'b00000_111111_00000;     //RGB565 
localparam GRAY   = 16'b11000_110000_11000;     //RGB565 

reg border_flag;

  assign VGA_R = (border_flag) ? 4'b1111 : 4'b0000;
  assign VGA_G = (border_flag) ? 4'b1111 : 4'b0000;
  assign VGA_B = (border_flag) ? 4'b1111 : 4'b0000;

//判断坐标是否落在矩形方框边界上

always @(posedge lcd_clk or negedge sys_rst_n) begin
    if(!sys_rst_n) begin	//初始化
			border_flag <= 0;
		end
    else begin

            //判断上下边界
            if((pixel_xpos >  left_pos) && (pixel_xpos < right_pos) && ((pixel_ypos == up_pos) ||(pixel_ypos == down_pos)) )  
				border_flag <= 1;
           //判断左右边界
            else if((pixel_ypos > up_pos) && (pixel_ypos < down_pos) && ((pixel_xpos == left_pos) ||(pixel_xpos == right_pos)) )     
				border_flag <= 1;
            else 
                border_flag <= 0;

    end 
end 

endmodule
*/