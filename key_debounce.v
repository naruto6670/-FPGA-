module key_debounce(
    input clk_50ms,       // 消抖采样时钟，为了更好的效果已改为20ms
    input sys_rst_n,      // 复位信号（低有效）
    input up,             // 原始上键信号（带抖动）
    input down,           // 原始下键信号（带抖动）
    input left,           // 原始左键信号（带抖动）
    input right,          // 原始右键信号（带抖动）
    input middle,         // 原始中间键信号（带抖动）
    output reg up_clean,  // 消抖后上键信号（稳定）
    output reg down_clean,// 消抖后下键信号（稳定）
    output reg left_clean,// 消抖后左键信号（稳定）
    output reg right_clean,// 消抖后右键信号（稳定）
    output reg middle_clean// 消抖后中间键信号（稳定）
);

// 按键状态寄存器（存储前一次采样值）
reg up_prev = 1'b0;
reg down_prev = 1'b0;
reg left_prev = 1'b0;
reg right_prev = 1'b0;
reg middle_prev = 1'b0;

// 消抖逻辑：仅当当前采样值与前一次采样值一致时，才更新稳定输出
// 采样时钟为20ms，两次采样一致即确保按键稳定
always @(posedge clk_50ms or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        // 复位时，稳定输出为0（未按下状态）
        up_clean    <= 1'b0;
        down_clean  <= 1'b0;
        left_clean  <= 1'b0;
        right_clean <= 1'b0;
        middle_clean<= 1'b0;
        
        // 复位前一次采样值
        up_prev     <= 1'b0;
        down_prev   <= 1'b0;
        left_prev   <= 1'b0;
        right_prev  <= 1'b0;
        middle_prev <= 1'b0;
    end else begin
        // 1. 上键消抖
        if (up == up_prev) begin
            up_clean <= up; // 两次采样一致，输出稳定值
        end
        up_prev <= up; // 无论是否满足条件，都将当前up存入up_prev，作为下一拍的 “上一次采样值”
        
        // 2. 下键消抖
        if (down == down_prev) begin
            down_clean <= down;
        end
        down_prev <= down;
        
        // 3. 左键消抖
        if (left == left_prev) begin
            left_clean <= left;
        end
        left_prev <= left;
        
        // 4. 右键消抖
        if (right == right_prev) begin
            right_clean <= right;
        end
        right_prev <= right;
        
        // 5. 中间键消抖
        if (middle == middle_prev) begin
            middle_clean <= middle;
        end
        middle_prev <= middle;
    end
end

endmodule