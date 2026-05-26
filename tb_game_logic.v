`timescale 1ns/1ps

module tb_game_logical();

reg clk_1s;
reg clk_50ms;
reg sys_rst_n;
reg up,down,left,right,middle;

// 输出信号
wire [10:0] mole_left;
wire [10:0] mole_top;
wire mole_hit;
wire [6:0] score;
wire [6:0] time_left;
wire game_start;
wire game_over;
wire [2:0] mole_pos;

// 实例化 DUT
game_logic dut(
    .clk_1s(clk_1s),
    .clk_50ms(clk_50ms),
    .sys_rst_n(sys_rst_n),
    .up(up), .down(down), .left(left), .right(right), .middle(middle),
    .mole_left(mole_left),
    .mole_top(mole_top),
    .mole_hit(mole_hit),
    .score(score),
    .time_left(time_left),
    .game_start(game_start),
    .game_over(game_over),
    .mole_pos(mole_pos)
);

// --------------------------
// 产生 1 秒时钟（周期=1s=1e9ns）
// 模拟中缩短为 1000ns 好观察
// --------------------------
initial clk_1s = 0;
always #500 clk_1s = ~clk_1s;     // 周期 1000ns

// --------------------------
// 产生 50ms 时钟
// 也同时缩短比例：周期=50ns
// --------------------------
initial clk_50ms = 0;
always #25 clk_50ms = ~clk_50ms;

// --------------------------
// 主测试流程
// --------------------------
initial begin
    $dumpfile("wave.vcd");
    // 导出 tb 下的 dut 及其所有内部信号，便于在波形中观察跨域信号
    $dumpvars(0, tb_game_logical.dut);

    // 初始化
    up = 0; down = 0; left = 0; right = 0; middle = 0;
    sys_rst_n = 0;

    #100;
    sys_rst_n = 1;
    #200;

    // -----------------------------
    // Case1：单次击中（比如 mole_pos=上）
    // -----------------------------
    $display("===== Case 1: 单次击中 =====");

    #100;
    up = 1;         // 击中地鼠
    #50;
    up = 0;

    #2000;          // 观察是否加1分并产生 ack

    // -----------------------------
    // Case2：快速连按两次（应只加 1 分）
    // -----------------------------
    $display("===== Case 2: 快速连续击中 =====");

    #200;
    up = 1;
    #50;
    up = 0;

    #50;
    up = 1;
    #50;
    up = 0;

    #2000;          // 观察只加一次分

    // -----------------------------
    // Case3：分开两次击中，会加两分
    // -----------------------------
    $display("===== Case 3: 两次分离击中 =====");

    #2000;
    up = 1; #50; up = 0;

    #2000;
    up = 1; #50; up = 0;

    #2000;

    $finish;
end

endmodule