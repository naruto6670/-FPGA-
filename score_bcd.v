module score_bcd(
    input sys_rst_n,          // 复位信号（低有效）
    input [6:0] score,        // 输入分数（0~99，用7位足够覆盖0~99）
    output reg [3:0] score_tens,  // 分数十位BCD码（0~9）
    output reg [3:0] score_ones   // 分数个位BCD码（0~9）
);
always @(*) begin
    if(!sys_rst_n) begin
      score_tens <= 4'b0000;
      score_ones <= 4'b0000;
    end
    else begin
      if(score>99) begin
        score_tens<=4'd9;
        score_ones<=4'd9;
      end
      else begin
        score_tens<=score/10; //拆分逻辑
        score_ones<=score%10;
      end
    end
end
endmodule