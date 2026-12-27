

module VIP_Draw_Box(
//global clock
	input				clk				, //cmos video pixel clock
	input				rst_n			,//global reset

	//Image data prepred to be processd
	input				per_frame_vsync	,//Prepared Image data vsync valid signal
	input				per_frame_href	,//Prepared Image data href vaild  signal
	input				per_frame_clken	,//Prepared Image data output/capture enable clock	
	input		[23:0]	per_img_rgb		,//Prepared Image red data to be processed
	
	input [10:0]        hcnt			,
    input [10:0]        vcnt			,
	input [9:0]  		max_line_left	,
	input [9:0]  		max_line_right	,
	input [9:0]  		max_line_up		,
	input [9:0]  		max_line_down	,
	//Image data has been processd
	output				post_frame_vsync,	//Processed Image data vsync valid signal
	output				post_frame_href	,	//Processed Image data href vaild  signal
	output				post_frame_clken,	//Processed Image data output/capture enable clock	
	output		[23:0]	post_img_rgb		//Processed Image brightness output
	
);

reg	[23:0]				img_rgb_r			;
reg 					per_frame_vsync_r	;
reg 					per_frame_href_r	;
reg 					per_frame_clken_r	;

always @(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		per_frame_vsync_r	 <= 0		;
		per_frame_href_r	 <= 0    ;
		per_frame_clken_r	 <= 0	    ;
	end
	else begin
		per_frame_vsync_r	 <= per_frame_vsync		;
		per_frame_href_r	 <= per_frame_href	    ;
		per_frame_clken_r	 <= per_frame_clken	    ;
  end
end

assign post_frame_vsync = per_frame_vsync_r	;
assign post_frame_href	= per_frame_href_r	;
assign post_frame_clken = per_frame_clken_r	;
assign post_img_rgb	 	= img_rgb_r; 
 //画框
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
		img_rgb_r	 <= 24'h00000;
    end
    else if((hcnt >= max_line_left+10 && hcnt <= max_line_left+12)&&(vcnt>=max_line_up&&vcnt <= max_line_down))    //|| vcnt == y	V_DISP-345		V_DISP-255
		img_rgb_r <= {8'hff,8'h0,8'h00};        //竖向红线1	
	
	else if((hcnt >= max_line_right+10 && hcnt <= max_line_right+12)&&(vcnt>=max_line_up&&vcnt <= max_line_down))    //|| vcnt == y
        img_rgb_r <= {8'hff,8'h0,8'h00};        //竖向红线2
	
    else if((vcnt>=max_line_up&&vcnt <= max_line_up+2)&&(hcnt >= max_line_left+10 && hcnt <= max_line_right+10))// || hcnt == x1 || hcnt == x2
        img_rgb_r <= {8'hff,8'h0,8'h00};        //横向红线1   
	
	else if((vcnt>=max_line_down&&vcnt <= max_line_down+2)&&(hcnt >= max_line_left+10 && hcnt <= max_line_right+10))// || hcnt == x1 || hcnt == x2
        img_rgb_r <= {8'hff,8'h0,8'h00};        //横向红线2  
	else 
		img_rgb_r	<=	per_img_rgb	;    
end
/*  //画框
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
		img_rgb_r	 <= 24'h00000;
    end
    else  begin    //有效显示区域
        if((hcnt >= max_line_left+10 && hcnt <= max_line_left+12)&&(vcnt>=max_line_up&&vcnt <= max_line_down))    //|| vcnt == y	V_DISP-345		V_DISP-255
			img_rgb_r <= {8'hff,8'h0,8'h00};        //竖向红线1	
		else
			img_rgb_r	<=	per_img_rgb	;
		if((hcnt >= max_line_right+10 && hcnt <= max_line_right+12)&&(vcnt>=max_line_up&&vcnt <= max_line_down))    //|| vcnt == y
            img_rgb_r <= {8'hff,8'h0,8'h00};        //竖向红线2
		else
			img_rgb_r	<=	per_img_rgb	;
        if((vcnt>=max_line_up&&vcnt <= max_line_up+2)&&(hcnt >= max_line_left+10 && hcnt <= max_line_right+10))// || hcnt == x1 || hcnt == x2
            img_rgb_r <= {8'hff,8'h0,8'h00};        //横向红线1   
		else
			img_rgb_r	<=	per_img_rgb	;
		if((vcnt>=max_line_down&&vcnt <= max_line_down+2)&&(hcnt >= max_line_left+10 && hcnt <= max_line_right+10))// || hcnt == x1 || hcnt == x2
            img_rgb_r <= {8'hff,8'h0,8'h00};        //横向红线2  
		else
			img_rgb_r	<=	per_img_rgb	;
    end
end */


endmodule