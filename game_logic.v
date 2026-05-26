module game_logic(
    input clk_1s,
    input clk_50ms,
    input sys_rst_n,
    input up,down,left,right,middle,
    output reg [10:0] mole_left,
    output reg [10:0] mole_top,
    output reg mole_hit,
    output reg [6:0] score,
    output reg [6:0] time_left,
    output reg game_start,
    output reg game_over,
    output reg [2:0] mole_pos = 0
);
//地鼠尺寸
localparam MOLE_WIDTH = 80;
localparam MOLE_HEIGHT = 80;
// 地鼠位置序列指示
reg [4:0] pos_index = 0;

// 50ms域（请求方）
reg hit_flag_50ms = 0;    // 击中请求：50ms域置1，通知1s域计分
reg ack_sync1 = 0;        // 1s域ack信号同步到50ms域（一级）
reg ack_sync2 = 0;        // 1s域ack信号同步到50ms域（二级）

// 1s域（响应方）
reg hit_sync1 = 0;        // 50ms域hit_flag同步到1s域（一级）
reg hit_sync2 = 0;        // 50ms域hit_flag同步到1s域（二级）
reg hit_sync2_d = 0;      // hit_sync2打拍，用于上升沿检测
reg ack_1s = 0;           // 1s域确认信号：通知50ms域“计分完成”

// 地鼠位置序列
wire [2:0] position[0:19];
assign position[0] = 0;  // 上
assign position[1] = 4;  // 下
assign position[2] = 2;  // 中
assign position[3] = 1;  // 左
assign position[4] = 3;  // 右
assign position[5] = 0;
assign position[6] = 4;
assign position[7] = 1;
assign position[8] = 2;
assign position[9] = 4;
assign position[10] = 0;
assign position[11] = 2;
assign position[12] = 1;
assign position[13] = 3;
assign position[14] = 1;
assign position[15] = 0;
assign position[16] = 3;
assign position[17] = 2;
assign position[18] = 1;
assign position[19] = 4;

always @(posedge clk_1s or negedge sys_rst_n) begin
  if(!sys_rst_n) begin 	//复位为低电平时，优先执行此分支
    pos_index <= 0;  //位置序列从第一个开始
    score <= 0;  		//积分清零
    time_left <= 30;  //游戏时间变满，在这里也可修改游戏时间
    game_start <= 0;  //开始标志=0
    game_over <= 0;   //结束标志=0
    // 复位跨时域握手信号
    hit_sync1 <= 0;
    hit_sync2 <= 0;
    hit_sync2_d <= 0;
    ack_1s <= 0;
  end
  else begin
    pos_index <= (pos_index >= 19) ? 0 : (pos_index + 1);// 判断地鼠位置序列与19的关系，若大于，三目运算为真，返回0
    mole_pos <= position[pos_index];
    //用 1s 时钟采样 50ms 域的击中标志 hit_flag_50ms
    hit_sync1 <= hit_flag_50ms; 	//第一级采样
    hit_sync2 <= hit_sync1;	//第二级采样，两级采样确保效果足够好
    // hit_sync2：当前 1s 时钟沿的同步后请求信号，hit_sync2_d：上一个 1s 时钟沿的hit_sync2值；
	 //只有当 “当前为 1、上一拍为 0”（上升沿）时，才触发计分，杜绝了重复计分的可能性
    if (hit_sync2 & ~hit_sync2_d) begin //
      score <= score + 1;	//分数+1
      ack_1s <= 1; // 生成一个1s域的ack信号，通知50ms域已处理
    end else begin
      ack_1s <= 0;
    end
    hit_sync2_d <= hit_sync2; // 保持上一周期状态用于边沿检测
    //倒计时和游戏状态
    if(game_start && !game_over) begin 	//若游戏已开始且游戏未结束
	 time_left <= (time_left>0)?(time_left-1):0; 	//剩余时间大于0则时间-1，不大于0则赋值为0
      game_over <= (time_left==0);	//若剩余时间等于0为真，把1赋给game_over
    end
    
    if(!game_start && (up || down || left || right || middle)) begin  //游戏未开始且有任意按键按下
      game_start <= 1;
    end
  end
end
//
always @(posedge clk_50ms or negedge sys_rst_n)begin
  if(!sys_rst_n) begin
    mole_left <= 360;
    mole_top <= 80;
  end
  else begin
        case (mole_pos)
            3'b000 :begin  // 上
                mole_left <= 360;  // X=360（800-80)/2=360，水平居中
                mole_top <= 80;    // Y=80（160-80)/2=80，中上格居中
            end
            3'b001 :begin  // 左
                mole_left <= 60;   // X=60（200-80)/2=60，左中格居中
                mole_top <= 200;   // Y=200（480/2 - 40=200，垂直居中）
            end
            3'b010:begin   // 中
                mole_left <= 360;  // X=360，水平居中
                mole_top <= 200;   // Y=200，垂直居中
            end
            3'b011:begin   // 右
                mole_left <= 660;  // X=660（800-200 - 40=660，右中格居中）
                mole_top <= 200;   // Y=200，垂直居中
            end
            3'b100: begin  // 下
                mole_left <= 360;  // X=360，水平居中
                mole_top <= 320;   // Y=320（480-160 + (160-80)/2=320，中下格居中）
            end
            default: begin  // 异常默认正中
                mole_left <= 360;
                mole_top <= 200;
            end
    endcase

  end
end
always@(posedge clk_50ms or negedge sys_rst_n) begin
  if(!sys_rst_n) begin
    mole_hit <= 0;
    hit_flag_50ms <= 0;
    ack_sync1 <= 0;
    ack_sync2 <= 0;
  end
  else begin
    case (mole_pos)
    0: mole_hit <= up;//当地鼠位置为上（0）时，如果up按下，则mole_hit为真，如果没有按下，说明没有打到
    1: mole_hit <= left;
    2: mole_hit <= middle;
    3: mole_hit <= right;
    4: mole_hit <= down;
    default: mole_hit <= 0;   
    endcase
    // 将击中事件标记为50ms域内的请求信号（脉冲或保持），等待1s域确认
    if (mole_hit)
      hit_flag_50ms <= 1;

    // 将1s域的ack信号同步到50ms域（两级同步），用于清除hit请求
    ack_sync1 <= ack_1s;
    ack_sync2 <= ack_sync1;
    if (ack_sync2)
      hit_flag_50ms <= 0;	//清除击中请求，一次握手流程结束
  end
end
endmodule