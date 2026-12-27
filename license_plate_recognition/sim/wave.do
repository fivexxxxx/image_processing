add wave -divider {bmp_sim_VIP_rbg2YCbcr_projection_tb}
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/*

#add wave -divider {u_VIP_vertical_projection}
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_vertical_projection/*
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_vertical_projection/per_frame_clken 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_vertical_projection/per_frame_href 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_vertical_projection/per_frame_vsync 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_vertical_projection/per_img_Bit 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_vertical_projection/rise_flag
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_vertical_projection/rd_data_d1
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_vertical_projection/rd_data_d2
#
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_vertical_projection/ram_rd_data 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_vertical_projection/x_cnt 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_vertical_projection/y_cnt 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_vertical_projection/max_x1 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_vertical_projection/max_x2 
add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_vertical_projection/max_line_left 
add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_vertical_projection/max_line_right 

#本次用管下面的水平投影的要观察的信号

add wave -divider {VIP_horizon_projection}
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_horizon_projection/*

#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_horizon_projection/per_frame_clken 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_horizon_projection/per_frame_href 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_horizon_projection/per_frame_vsync 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_horizon_projection/per_img_Bit 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_horizon_projection/rise_flag
##add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_horizon_projection/project_done_flag 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_horizon_projection/rd_data_d2
#                                                                       
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_horizon_projection/ram_rd_data 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_horizon_projection/x_cnt 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_horizon_projection/y_cnt 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_horizon_projection/max_x1 
#add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_horizon_projection/max_x2 
add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_horizon_projection/max_line_up
add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_horizon_projection/max_line_down 
#画图 

add wave -divider {u_VIP_text_location}
add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_VIP_text_location/*

add wave -divider {u_lcd_display}
add wave -position insertpoint sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_lcd_display/*
