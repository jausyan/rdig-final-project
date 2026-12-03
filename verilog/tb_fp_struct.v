`timescale 1ms/1us
module tb_fp_rdig;
  reg CLK = 0, RST_n = 0;
  wire [6:0] DISP1, DISP2;
  wire LED_CLK, LED_Q0, LED_Q1;

  fp_rdig dut(.CLK(CLK), .RST_n(RST_n), .DISP1(DISP1), .DISP2(DISP2),
              .LED_CLK(LED_CLK), .LED_Q0(LED_Q0), .LED_Q1(LED_Q1));

  always #500 CLK = ~CLK;                       // clock 1 Hz (pengganti NE555)

  function [7:0] ch(input [6:0] s);             // {A..G} -> karakter
    case (s)
      7'b1111110: ch = "0";  7'b1111001: ch = "3";
      7'b1110000: ch = "7";  7'b1111011: ch = "9";
      7'b1110111: ch = "A";  7'b0011111: ch = "b";
      7'b1001110: ch = "C";  7'b1000111: ch = "F";
      default:    ch = "?";
    endcase
  endfunction

  reg [15:0] expct [0:3];
  integer i, err = 0;
  initial begin
    expct[0] = "3A"; expct[1] = "b7"; expct[2] = "0F"; expct[3] = "9C";
    $dumpfile("fp_rdig.vcd");
    $dumpvars(0, tb_fp_rdig);
    #100 RST_n = 1;                              // lepas reset -> mulai dari 00
    $display(" clk | Q1 Q0 | DISP1   DISP2   | tampil | cek");
    for (i = 0; i < 8; i = i + 1) begin
      #10;
      $display("  %0d  |  %b  %b | %b %b |   %s%s   | %s", i, LED_Q1, LED_Q0,
               DISP1, DISP2, ch(DISP1), ch(DISP2),
               ({ch(DISP1), ch(DISP2)} === expct[i%4]) ? "OK" : "SALAH");
      if ({ch(DISP1), ch(DISP2)} !== expct[i%4]) err = err + 1;
      @(posedge CLK);
    end
    if (err == 0) $display("PASS: urutan 3A -> b7 -> 0F -> 9C sesuai");
    else          $display("FAIL: %0d state tidak sesuai", err);
    $finish;
  end
endmodule
