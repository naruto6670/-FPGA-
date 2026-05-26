module lcd_driver(
    input lcd_clk,         // LCD驱动时钟 (33.33MHz)
    input sys_rst_n,       // 复位信号（低有效）
    output lcd_hs,         // LCD行同步信号
    output lcd_vs,         // LCD场同步信号
    output lcd_de,         // LCD数据使能
	 output lcd_bl,
	 output lcd_rst,
	 output lcd_pclk,
    output [10:0] pixel_xpos, // 像素横坐标
    output [10:0] pixel_ypos  // 像素纵坐标
);

// LCD时序参数（800x480@60Hz）
parameter H_SYNC = 11'd46;   // 行同步
parameter H_BACK = 11'd0;    // 行显示后沿
parameter H_DISP = 11'd800;  // 行有效数据
parameter H_FRONT = 11'd210; // 行显示前沿
parameter H_TOTAL = 11'd1056;// 行扫描周期

parameter V_SYNC = 11'd23;   // 场同步
parameter V_BACK = 11'd0;    // 场显示后沿
parameter V_DISP = 11'd480;  // 场有效数据
parameter V_FRONT = 11'd22;  // 场显示前沿
parameter V_TOTAL = 11'd525; // 场扫描周期

// 计数器
reg [10:0] cnt_h;
reg [10:0] cnt_v;

wire lcd_en;
wire data_req;

// 行计数器，水平方向
always @(posedge lcd_clk or negedge sys_rst_n) begin
    if (!sys_rst_n)
        cnt_h <= 11'd0;
    else begin
        if(cnt_h < H_TOTAL - 1'b1)	//未到1行总周期，1055
            cnt_h <= cnt_h + 1'b1; //计数器+1
        else
            cnt_h <= 11'd0;  //一行扫完后清零
    end
end

// 场计数器，垂直方向
always @(posedge lcd_clk or negedge sys_rst_n) begin
    if (!sys_rst_n)
        cnt_v <= 11'd0;
    else if(cnt_h == H_TOTAL - 1'b1) begin //仅当行计数器计满一行（1055）时，场计数器才更新
        if(cnt_v < V_TOTAL - 1'b1) //未到一帧总行数（524）
            cnt_v <= cnt_v + 1'b1;
        else
            cnt_v <= 11'd0;	//到总行数后清零，开始下一帧扫描
    end
end

// 有效显示区域判断
assign lcd_en = (((cnt_h > H_SYNC+H_BACK) && (cnt_h <= H_SYNC+H_BACK+H_DISP)) && 
                ((cnt_v > V_SYNC+V_BACK) && (cnt_v <= V_SYNC+V_BACK+V_DISP))) ? 1'b1 : 1'b0;//在有效区域内，赋值为1
//水平方向：cnt_h > 46+0=46 且 cnt_h ≤ 46+0+800=846（对应 800 个有效像素）
//垂直方向：cnt_v > 23+0=23 且 cnt_v ≤ 23+0+480=503（对应 480 行有效像素）

// 提前一个时钟周期请求数据
assign data_req = (((cnt_h > H_SYNC+H_BACK-1'b1) && (cnt_h <= H_SYNC+H_BACK+H_DISP-1'b1)) && //有效区域-1
                  ((cnt_v > V_SYNC+V_BACK) && (cnt_v <= V_SYNC+V_BACK+V_DISP))) ? 1'b1 : 1'b0;//垂直不变

// 像素坐标计算
//data_req=1 时：cnt_h 减去 “行同步 + 后沿 - 1”（46+0-1=45），得到 0~799 的有效横坐标
assign pixel_xpos = data_req ? (cnt_h - (H_SYNC + H_BACK - 1'b1)) : 11'd0;//无效区域坐标清零
assign pixel_ypos = data_req ? ((cnt_v - (V_SYNC + V_BACK - 1'b1)) - 1'b1) : 11'd0;

// LCD同步信号（根据LCD手册配置，这里保持高电平有效）
assign lcd_hs = 1'b1;
assign lcd_vs = 1'b1;
assign lcd_de = lcd_en;
assign lcd_bl = 1'b1;
assign lcd_rst =1'b1;
assign lcd_pclk = lcd_clk;


endmodule