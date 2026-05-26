module lcd_display(
    input         lcd_clk,                 // LCD驱动时钟（33.33MHz）
    input  [10:0] pixel_xpos,              // LCD像素X坐标（0~799）
    input  [10:0] pixel_ypos,              // LCD像素Y坐标（0~479）
    input  [10:0] mole_left,               // 地鼠左上角X坐标（来自游戏逻辑）
    input  [10:0] mole_top,                // 地鼠左上角Y坐标（来自游戏逻辑）
    input         mole_hit,                // 地鼠击中标志（高有效）
    input         game_start,              // 游戏开始标志（高有效）
    input         game_over,               // 游戏结束标志（高有效）
    input  [2:0]  mole_pos,                // 地鼠位置编码（0~4对应5个九宫格位置）
    output reg [23:0] pixel_data           // LCD像素输出（RGB888格式）
);

// 1. 参数定义
// 地鼠图片参数（80x80）
localparam MOLE_WIDTH  = 80;
localparam MOLE_HEIGHT = 80;

// 文字图片通用参数（64x64）
localparam TEXT_WIDTH  = 64;
localparam TEXT_HEIGHT = 64;

// 「游戏结束」4个文字的显示坐标（横向居中）
localparam YOU_X  = 272;  localparam YOU_Y  = 180;  // 游
localparam XI_X   = 336;  localparam XI_Y   = 180;  // 戏
localparam JIE_X  = 400;  localparam JIE_Y  = 180;  // 结
localparam SHU_X  = 464;  localparam SHU_Y  = 180;  // 束

// 三字名显示坐标
// 居中计算：(800 - 3*64)/2 = 304
localparam NAME1_X = 304;  localparam NAME1_Y = 300;  // 名字第一个字
localparam NAME2_X = 368;  localparam NAME2_Y = 300;  // 名字第二个字
localparam NAME3_X = 432;  localparam NAME3_Y = 300;  // 名字第三个字

// 九宫格背景参数
localparam GRID_W = 266;  // 九宫格单格宽度
localparam GRID_H = 160;  // 九宫格单格高度
localparam GRID_LINE_W = 2; // 九宫格线条宽度

// 颜色定义
localparam COLOR_BLACK   = 24'h000000;  // 黑色
localparam COLOR_WHITE   = 24'hFFFFFF;  // 白色
localparam COLOR_GREEN   = 24'h00FF00;  // 绿色（地鼠位置高亮）
localparam COLOR_BLUE    = 24'h0000FF;  // 蓝色（九宫格背景）
localparam COLOR_GAMEOVER_BG = COLOR_WHITE; // 游戏结束背景色

// 2. 模块实例化（ROM IP核）
// --------------------------
// 地鼠图片ROM（lx.v）
wire [12:0] mole_rom_addr;
wire [23:0] mole_rom_color;
lx lx_inst(
    .address(mole_rom_addr),
    .clock  (lcd_clk),
    .q      (mole_rom_color)
);

// ===== 「游戏结束」ROM =====
// 「游」字ROM（64x64）
wire [11:0] you_addr;
wire [23:0] you_color;
you you_inst(
    .address(you_addr),
    .clock  (lcd_clk),
    .q      (you_color)
);

// 「戏」字ROM（64x64）
wire [11:0] xi_addr;
wire [23:0] xi_color;
xi xi_inst(
    .address(xi_addr),
    .clock  (lcd_clk),
    .q      (xi_color)
);

// 「结」字ROM（64x64）
wire [11:0] jie_addr;
wire [23:0] jie_color;
jie jie_inst(
    .address(jie_addr),
    .clock  (lcd_clk),
    .q      (jie_color)
);

// 「束」字ROM（64x64）
wire [11:0] shu1_addr;
wire [23:0] shu1_color;
shu1 shu1_inst(
    .address(shu1_addr),
    .clock  (lcd_clk),
    .q      (shu1_color)
);

// ===== 三字名ROM =====
// 名字第一个字
wire [11:0] name1_addr;
wire [23:0] name1_color;
yang yang_inst(  
    .address(name1_addr),
    .clock  (lcd_clk),
    .q      (name1_color)
);

// 名字第二个字
wire [11:0] name2_addr;
wire [23:0] name2_color;
shu2 shu2_inst(  
    .address(name2_addr),
    .clock  (lcd_clk),
    .q      (name2_color)
);

// 名字第三个字
wire [11:0] name3_addr;
wire [23:0] name3_color;
jiang jiang_inst(  
    .address(name3_addr),
    .clock  (lcd_clk),
    .q      (name3_color)
);

// 3. 地址计算 + 有效区域判断
// ===== 地鼠图片 =====
wire mole_valid = (pixel_xpos >= mole_left) && (pixel_xpos < mole_left + MOLE_WIDTH) &&//地鼠有效显示区域：当前像素在“地鼠左上角坐标+宽”范围内
                 (pixel_ypos >= mole_top)  && (pixel_ypos < mole_top + MOLE_HEIGHT);
// 地鼠ROM相对地址：将屏幕绝对坐标转换为ROM内部相对坐标（0~79）
wire [6:0] mole_x = pixel_xpos - mole_left;
wire [6:0] mole_y = pixel_ypos - mole_top;
assign mole_rom_addr = mole_y * MOLE_WIDTH + mole_x;//“行优先” 地址映射（先算行，再算列），对应 ROM 中图片的像素排列顺序。

// ===== 「游戏结束」文字 =====
wire you_valid  = (pixel_xpos >= YOU_X)  && (pixel_xpos < YOU_X + TEXT_WIDTH)  && (pixel_ypos >= YOU_Y)  && (pixel_ypos < YOU_Y + TEXT_HEIGHT);
//逻辑与地鼠相同，先判断是否在显示区域内
wire xi_valid   = (pixel_xpos >= XI_X)   && (pixel_xpos < XI_X + TEXT_WIDTH)   && (pixel_ypos >= XI_Y)   && (pixel_ypos < XI_Y + TEXT_HEIGHT);
wire jie_valid  = (pixel_xpos >= JIE_X)  && (pixel_xpos < JIE_X + TEXT_WIDTH)  && (pixel_ypos >= JIE_Y)  && (pixel_ypos < JIE_Y + TEXT_HEIGHT);
wire shu_valid  = (pixel_xpos >= SHU_X)  && (pixel_xpos < SHU_X + TEXT_WIDTH)  && (pixel_ypos >= SHU_Y)  && (pixel_ypos < SHU_Y + TEXT_HEIGHT);

assign you_addr  = (pixel_ypos - YOU_Y)  * TEXT_WIDTH + (pixel_xpos - YOU_X);//文字ROM地址计算（行优先）
assign xi_addr   = (pixel_ypos - XI_Y)   * TEXT_WIDTH + (pixel_xpos - XI_X);
assign jie_addr  = (pixel_ypos - JIE_Y)  * TEXT_WIDTH + (pixel_xpos - JIE_X);
assign shu1_addr = (pixel_ypos - SHU_Y)  * TEXT_WIDTH + (pixel_xpos - SHU_X);

// ===== 三字名 =====
wire name1_valid = (pixel_xpos >= NAME1_X) && (pixel_xpos < NAME1_X + TEXT_WIDTH) && //同上
                   (pixel_ypos >= NAME1_Y) && (pixel_ypos < NAME1_Y + TEXT_HEIGHT);
wire name2_valid = (pixel_xpos >= NAME2_X) && (pixel_xpos < NAME2_X + TEXT_WIDTH) && 
                   (pixel_ypos >= NAME2_Y) && (pixel_ypos < NAME2_Y + TEXT_HEIGHT);
wire name3_valid = (pixel_xpos >= NAME3_X) && (pixel_xpos < NAME3_X + TEXT_WIDTH) && 
                   (pixel_ypos >= NAME3_Y) && (pixel_ypos < NAME3_Y + TEXT_HEIGHT);

assign name1_addr = (pixel_ypos - NAME1_Y) * TEXT_WIDTH + (pixel_xpos - NAME1_X);
assign name2_addr = (pixel_ypos - NAME2_Y) * TEXT_WIDTH + (pixel_xpos - NAME2_X);
assign name3_addr = (pixel_ypos - NAME3_Y) * TEXT_WIDTH + (pixel_xpos - NAME3_X);

// ===== 九宫格背景 =====
wire [1:0] grid_x = pixel_xpos / GRID_W;  // 九宫格X分区（0~2），用当前坐标位置除以单格宽度
wire [1:0] grid_y = pixel_ypos / GRID_H;  // 九宫格Y分区（0~2）
// 九宫格线条：像素在格子边缘（宽度<2）则为线条
wire grid_line = (pixel_xpos % GRID_W < GRID_LINE_W) || (pixel_ypos % GRID_H < GRID_LINE_W); 

reg [23:0] grid_bg;
always @(*) begin
    if (!game_start) begin
        grid_bg = COLOR_BLACK;  // 游戏未开始：黑色背景
    end else begin
        // 地鼠位置高亮为绿色，其余为蓝色
        case (mole_pos)
            3'b000: grid_bg = (grid_x == 1 && grid_y == 0) ? COLOR_GREEN : COLOR_BLUE;//X1，Y0，对应中上
            3'b001: grid_bg = (grid_x == 0 && grid_y == 1) ? COLOR_GREEN : COLOR_BLUE;
            3'b010: grid_bg = (grid_x == 1 && grid_y == 1) ? COLOR_GREEN : COLOR_BLUE;
            3'b011: grid_bg = (grid_x == 2 && grid_y == 1) ? COLOR_GREEN : COLOR_BLUE;
            3'b100: grid_bg = (grid_x == 1 && grid_y == 2) ? COLOR_GREEN : COLOR_BLUE;
            default: grid_bg = COLOR_BLUE;//都不满足，给蓝色
        endcase
    end
end

// 4. 最终像素输出
// --------------------------
always @(posedge lcd_clk) begin
    if (game_over) begin
        // 游戏结束：先显示「游戏结束」，再显示三字名，背景白色
        if (you_valid)      pixel_data <= you_color;
        else if (xi_valid)  pixel_data <= xi_color;
        else if (jie_valid) pixel_data <= jie_color;
        else if (shu_valid) pixel_data <= shu1_color;
        else if (name1_valid) pixel_data <= name1_color;
        else if (name2_valid) pixel_data <= name2_color;
        else if (name3_valid) pixel_data <= name3_color;
        else                pixel_data <= COLOR_GAMEOVER_BG;//其他区域白色
    end else if (!game_start || mole_hit) begin
        // 游戏未开始 / 击中地鼠：显示九宫格（线条为白色）
        pixel_data <= grid_line ? COLOR_WHITE : grid_bg;//是线就显示线，否则显示格子颜色
		  //未开始时grid_bg是黑色，击中地鼠后有地鼠的格子是绿色，且地鼠图片被隐藏，有闪烁的击中反馈
    end else begin
        // 游戏中：显示地鼠 + 九宫格
        if (mole_valid) begin
            //图片转mif时地鼠图片的空白区域（图案外的 80x80 画布）：为了简化处理，统一赋值为黑色（24'h000000）
				//如果有无效部分，就令其显示背景，使显示更和谐
            pixel_data <= (mole_rom_color != COLOR_BLACK) ? mole_rom_color : grid_bg;
        end else begin//非地鼠区域
            pixel_data <= grid_line ? COLOR_WHITE : grid_bg;
        end
    end
end

endmodule