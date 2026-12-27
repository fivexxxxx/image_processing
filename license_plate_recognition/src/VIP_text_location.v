
module VIP_text_location
#(
	parameter	[9:0]	IMG_HDISP = 10'd640		,	//640*480
	parameter	[9:0]	IMG_VDISP = 10'd480
)
(
	//global clock
	input					clk					,
	input					rst_n				,

	//Image data prepred to be processd
	input					per_frame_vsync		,
	input					per_frame_href		,
	input					per_frame_clken		,
	input	[7:0]			per_img_red			,
	input   [7:0]       	per_img_green	    ,
	input   [7:0]       	per_img_blue	     ,
		
	//Image data has been processd	
	output					post_frame_vsync	,
	output					post_frame_href		,
	output					post_frame_clken	,
	output reg	[7:0]		post_img_red	,
	output reg	[7:0]		post_img_green	,
	output reg	[7:0]		post_img_blue	,
	output reg				out_en			,
	
	//Coordinates of license plate
	input [9:0] max_line_left 	, 
	input [9:0] max_line_right 	, 
	input [9:0] max_line_up 	, 
	input [9:0] max_line_down 		
);
// Define the output image dimensions
localparam [9:0] OUT_WIDTH = IMG_HDISP;
localparam [9:0] OUT_HEIGHT = IMG_VDISP;


// Define the input image data
reg [7:0] in_red;
reg [7:0] in_green;
reg [7:0] in_blue;

// Define the input image coordinates
reg [9:0] in_x;
reg [9:0] in_y;

// Define the output image coordinates
reg [9:0] out_x;
reg [9:0] out_y;

// Define the enable signal for the output image
//reg out_en;


// Process the input image data
always @ (posedge clk) begin
    if (rst_n == 1'b0) begin
        in_x <= 0;
        in_y <= 0;
        out_x <= 0;
        out_y <= 0;
        out_en <= 0;
        in_red <= 0;
        in_green <= 0;
        in_blue <= 0;
        post_img_red <= 0;
        post_img_green <= 0;
        post_img_blue <= 0;
    end else begin
        in_red <= per_img_red;
        in_green <= per_img_green;
        in_blue <= per_img_blue;
        in_x <= in_x + 1;
        if (in_x == IMG_HDISP - 1) begin
            in_x <= 0;
            in_y <= in_y + 1;
        end
    end
end

// Process the output image data
always @ (posedge clk) begin
    if (rst_n == 1'b0) begin
        out_x <= 0;
        out_y <= 0;
        out_en <= 0;
        post_img_red <= 0;
        post_img_green <= 0;
        post_img_blue <= 0;
    end else begin
        out_x <= out_x + 1;
        if (out_x == OUT_WIDTH - 1) begin
            out_x <= 0;
            out_y <= out_y + 1;
        end
        //if (out_x >= max_line_left && out_x < max_line_left + (max_line_right - max_line_left + 1) && out_y >= max_line_up && out_y < max_line_up + (max_line_down - max_line_up + 1)) begin
		if (out_x >= 193 && out_x < 193 + (470 - 193 + 1) && out_y >= 135 && out_y < 135 + (217 - 135 + 1)) begin
            out_en <= 1;
            post_img_red <= in_red;
            post_img_green <= in_green;
            post_img_blue <= in_blue;
        end else begin
            out_en <= 0;
            post_img_red <= 0;
            post_img_green <= 0;
            post_img_blue <= 0;
        end
    end
end
// Assign the output signals
assign post_frame_vsync = per_frame_vsync;
assign post_frame_href = per_frame_href;
assign post_frame_clken = per_frame_clken;
endmodule

//localparam [9:0] LP_WIDTH = 470 - 193 + 1;
//localparam [9:0] LP_HEIGHT = 217 - 135 + 1;

//localparam [9:0] LP_X = 193;
//localparam [9:0] LP_Y = 135;

/* assign post_img_red = out_red;
assign post_img_green = out_green;
assign post_img_blue = out_blue;
 */
 
 
 
/*
reg [9:0] per_xpos; 
reg [9:0] per_ypos; 

// License plate area extraction
wire in_plate_area; 

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        per_xpos <= 0; 
        per_ypos <= 0;
    end 
    else if(per_frame_href && per_frame_clken) begin
        if(per_xpos < IMG_HDISP - 1) 
            per_xpos <= per_xpos + 1'b1;
        else 
            per_xpos <= 0;
        if(per_ypos < IMG_VDISP - 1)
            per_ypos <= per_ypos + 1'b1;
        else
            per_ypos <= 0;
    end
end
assign in_plate_area = (per_frame_href && per_frame_clken &&  
                       (per_xpos >= max_line_left) && (per_xpos <= max_line_right) &&
                       (per_ypos >= max_line_up)   && (per_ypos <= max_line_down));  

// Output signals            
assign post_frame_vsync = per_frame_vsync; 
assign post_frame_href  = per_frame_href;
assign post_frame_clken = per_frame_clken;

always @(posedge clk or negedge rst_n) begin 
    if(!rst_n) begin
        post_img_red   <= 8'b0;
        post_img_green <= 8'b0;
        post_img_blue  <= 8'b0;
    end
    else begin
        if(in_plate_area) begin  //In license plate area
            post_img_red   <= per_img_red;
            post_img_green <= per_img_green;
            post_img_blue  <= per_img_blue; 
        end
        else begin              //Other area
            post_img_red   <= 8'b0; 
            post_img_green <= 8'b0;
            post_img_blue  <= 8'b0;
        end
    end
end 

endmodule
*/






























/*module VIP_text_location
#(
	parameter	[9:0]	IMG_HDISP = 10'd640		,	//640*480
	parameter	[9:0]	IMG_VDISP = 10'd480
)
(
	//global clock
	input				clk					,  				//cmos video pixel clock
	input				rst_n				,				//global reset

	//Image data prepred to be processd
	input				per_frame_vsync		,	//Prepared Image data vsync valid signal
	input				per_frame_href		,		//Prepared Image data href vaild  signal
	input				per_frame_clken		,	//Prepared Image data output/capture enable clock	
	input				per_img_Bit			,		//Prepared Image Bit flag outout(1: Value, 0:inValid)
		
	//Image data has been processd	
	output	reg			post_frame_vsync	,	//Processed Image data vsync valid signal
	output	reg			post_frame_href		,	//Processed Image data href vaild  signal
	output	reg			post_frame_clken	,	//Processed Image data output/capture enable clock	
	output	reg			post_img_Bit		,			//Processed Image Bit flag outout(1: Value, 0:inValid)
	
	//Coordinates of license plate
	input [9:0] max_line_left 				, //Vertical coordinate of left edge of license plate
	input [9:0] max_line_right 				, //Vertical coordinate of right edge of license plate
	input [9:0] max_line_up 				, //Horizontal coordinate of top edge of license plate
	input [9:0] max_line_down 					//Horizontal coordinate of bottom edge of license plate
);

reg [9:0] row_counter;
reg [9:0] col_counter;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        row_counter <= 0;
        col_counter <= 0;
        post_frame_vsync <= 0;
        post_frame_href <= 0;
        post_frame_clken <= 0;
        post_img_Bit <= 0;
    end
    else begin
        if (row_counter >= max_line_left && row_counter <= max_line_right &&
            col_counter >= max_line_up && col_counter <= max_line_down) begin
            post_frame_vsync <= per_frame_vsync;
            post_frame_href <= per_frame_href;
            post_frame_clken <= per_frame_clken;
            post_img_Bit <= per_img_Bit;
        end
        else begin
            post_frame_vsync <= 0;
            post_frame_href <= 0;
            post_frame_clken <= 0;
            post_img_Bit <= 0;
        end
        
        if (col_counter == IMG_HDISP - 1) begin
            row_counter <= row_counter + 1;
            col_counter <= 0;
        end
        else begin
            col_counter <= col_counter + 1;
        end
    end
end
endmodule
*/