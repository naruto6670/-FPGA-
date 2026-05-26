module gai7447(
     input A1,B1,C1,D1,  // 增加逗号分隔输入端口
     output reg a,b,c,d,e,f,g  // 增加逗号分隔输出端口，结尾加分号
    );  // 增加模块端口列表结束的括号和分号
    
always @(*) begin 
    case ({D1,C1,B1,A1})
        4'b0000: {a,b,c,d,e,f,g} = 7'b0000001;
        4'b0001: {a,b,c,d,e,f,g} = 7'b1001111;
        4'b0010: {a,b,c,d,e,f,g} = 7'b0010010;
        4'b0011: {a,b,c,d,e,f,g} = 7'b0000110;
        4'b0100: {a,b,c,d,e,f,g} = 7'b1001100;
        4'b0101: {a,b,c,d,e,f,g} = 7'b0100100;
        4'b0110: {a,b,c,d,e,f,g} = 7'b0100000;
        4'b0111: {a,b,c,d,e,f,g} = 7'b0001111;
        4'b1000: {a,b,c,d,e,f,g} = 7'b0000000;
        4'b1001: {a,b,c,d,e,f,g} = 7'b0000100;
        default: {a,b,c,d,e,f,g} = 7'b1111110;  
    endcase
end
endmodule  // 确保模块结束