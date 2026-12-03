`timescale 1ms/1us
// Testbench untuk fp_rdig
// Clock 1 Hz (periode 1000 ms) sebagai pengganti NE555

module tb_fp_rdig;
    reg CLK = 0;
    reg RST_n = 0;
    wire [6:0] DISP1, DISP2;
    wire LED_CLK, LED_Q0, LED_Q1;

    fp_rdig uut (
        .CLK(CLK), .RST_n(RST_n),
        .DISP1(DISP1), .DISP2(DISP2),
        .LED_CLK(LED_CLK), .LED_Q0(LED_Q0), .LED_Q1(LED_Q1)
    );

    always #500 CLK = ~CLK;

    // ubah pola segmen {a..g} jadi karakter supaya gampang dibaca
    function [7:0] seg2char;
        input [6:0] s;
        begin
            case (s)
                7'b1111110: seg2char = "0";
                7'b1111001: seg2char = "3";
                7'b1110000: seg2char = "7";
                7'b1111011: seg2char = "9";
                7'b1110111: seg2char = "A";
                7'b0011111: seg2char = "b";
                7'b1001110: seg2char = "C";
                7'b1000111: seg2char = "F";
                default:    seg2char = "?";
            endcase
        end
    endfunction

    reg [15:0] harapan [0:3];
    integer i;
    integer salah = 0;

    initial begin
        harapan[0] = "3A";
        harapan[1] = "b7";
        harapan[2] = "0F";
        harapan[3] = "9C";

        $dumpfile("fp_rdig.vcd");
        $dumpvars(0, tb_fp_rdig);

        // reset dulu supaya mulai dari 00
        #100 RST_n = 1;

        $display("clk  Q1 Q0  DISP1    DISP2    tampil  cek");
        for (i = 0; i < 8; i = i + 1) begin
            #10;
            if ({seg2char(DISP1), seg2char(DISP2)} == harapan[i % 4])
                $display("%2d   %b  %b   %b  %b  %s%s      OK",
                         i, LED_Q1, LED_Q0, DISP1, DISP2, seg2char(DISP1), seg2char(DISP2));
            else begin
                $display("%2d   %b  %b   %b  %b  %s%s      SALAH",
                         i, LED_Q1, LED_Q0, DISP1, DISP2, seg2char(DISP1), seg2char(DISP2));
                salah = salah + 1;
            end
            @(posedge CLK);
        end

        if (salah == 0)
            $display("Hasil: semua state sesuai (3A, b7, 0F, 9C)");
        else
            $display("Hasil: ada %0d state yang tidak sesuai", salah);

        $finish;
    end
endmodule
