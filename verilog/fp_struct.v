`timescale 1ms/1us
// Final Project Praktikum Rangkaian Digital
// Counter 2 bit + decoder 7 segment
// Urutan tampilan: 3A, b7, 0F, 9C (berulang)
//
// Rangkaian dibuat per IC sesuai wiring di breadboard/PCB:
// U1 = 74HC74, U2 = 74HC32, U3 = 74HC08, U4 = 74HC86
// Nama port pX artinya pin nomor X pada IC.

// 74HC74, dual D flip-flop (aktif di rising edge)
// pin 1 dan 13 = CLR (aktif low), pin 4 dan 10 = PRE (aktif low)
module ic7474(
    input  p1, p2, p3, p4,
    output reg p5,
    output p6,
    output p8,
    output reg p9,
    input  p10, p11, p12, p13
);
    assign p6 = ~p5;
    assign p8 = ~p9;

    // flip flop 1
    always @(posedge p3 or negedge p1 or negedge p4) begin
        if (!p1)
            p5 <= 1'b0;
        else if (!p4)
            p5 <= 1'b1;
        else
            p5 <= p2;
    end

    // flip flop 2
    always @(posedge p11 or negedge p13 or negedge p10) begin
        if (!p13)
            p9 <= 1'b0;
        else if (!p10)
            p9 <= 1'b1;
        else
            p9 <= p12;
    end
endmodule

// 74HC32, 4 gerbang OR 2 input
module ic7432(input p1, p2, p4, p5, p9, p10, p12, p13,
              output p3, p6, p8, p11);
    assign p3  = p1 | p2;
    assign p6  = p4 | p5;
    assign p8  = p9 | p10;
    assign p11 = p12 | p13;
endmodule

// 74HC08, 4 gerbang AND 2 input
module ic7408(input p1, p2, p4, p5, p9, p10, p12, p13,
              output p3, p6, p8, p11);
    assign p3  = p1 & p2;
    assign p6  = p4 & p5;
    assign p8  = p9 & p10;
    assign p11 = p12 & p13;
endmodule

// 74HC86, 4 gerbang XOR 2 input
module ic7486(input p1, p2, p4, p5, p9, p10, p12, p13,
              output p3, p6, p8, p11);
    assign p3  = p1 ^ p2;
    assign p6  = p4 ^ p5;
    assign p8  = p9 ^ p10;
    assign p11 = p12 ^ p13;
endmodule

// Rangkaian utama
// CLK dari NE555, RST_n cuma dipakai waktu simulasi (di hardware CLR ke VCC)
// DISP1 dan DISP2 urutannya {a,b,c,d,e,f,g}, aktif high (common cathode)
module fp_rdig(
    input  CLK,
    input  RST_n,
    output [6:0] DISP1,
    output [6:0] DISP2,
    output LED_CLK,
    output LED_Q0,
    output LED_Q1
);
    wire vcc = 1'b1;
    wire gnd = 1'b0;

    wire Q0, Q0n, Q1, Q1n;
    wire X1, X2, F1, G1, D2, E1;
    wire nc1, nc2, nc3, nc4, nc5, nc6;  // output gerbang yang tidak dipakai

    // counter ripple 2 bit
    // FF1 toggle tiap clock (D dari Q0'), FF2 di-clock dari Q0'
    ic7474 U1 (
        .p1(RST_n), .p2(Q0n), .p3(CLK), .p4(vcc),
        .p5(Q0), .p6(Q0n), .p8(Q1n), .p9(Q1),
        .p10(vcc), .p11(Q0n), .p12(Q1n), .p13(RST_n)
    );

    // OR: X1 = Q1+Q0', F1 = Q1+Q0, G1 = Q1'+Q0, X2 = Q1+Q0'
    ic7432 U2 (
        .p1(Q1),  .p2(Q0n),  .p3(X1),
        .p4(Q1),  .p5(Q0),   .p6(F1),
        .p9(Q1n), .p10(Q0),  .p8(G1),
        .p12(Q1), .p13(Q0n), .p11(X2)
    );

    // AND: D2 = Q1.Q0, sisa input di-ground
    ic7408 U3 (
        .p1(Q1),   .p2(Q0),   .p3(D2),
        .p4(gnd),  .p5(gnd),  .p6(nc1),
        .p9(gnd),  .p10(gnd), .p8(nc2),
        .p12(gnd), .p13(gnd), .p11(nc3)
    );

    // XOR: E1 = Q1 xor Q0, sisa input di-ground
    ic7486 U4 (
        .p1(Q1),   .p2(Q0),   .p3(E1),
        .p4(gnd),  .p5(gnd),  .p6(nc4),
        .p9(gnd),  .p10(gnd), .p8(nc5),
        .p12(gnd), .p13(gnd), .p11(nc6)
    );

    // display 1 (kiri): a=X1 b=X1 c=1 d=1 e=E1 f=F1 g=G1
    assign DISP1 = {X1, X1, vcc, vcc, E1, F1, G1};
    // display 2 (kanan): a=1 b=Q1' c=Q1' d=D2 e=X2 f=X2 g=Q0'
    assign DISP2 = {vcc, Q1n, Q1n, D2, X2, X2, Q0n};

    // LED indikator
    assign LED_CLK = CLK;
    assign LED_Q0  = Q0;
    assign LED_Q1  = Q1;
endmodule
