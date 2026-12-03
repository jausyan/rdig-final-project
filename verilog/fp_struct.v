`timescale 1ms/1us
// =====================================================================
// FP RDIG Gasal 2026/2027 - Counter 2-bit (74HC74) + decoder 7-segment
// Tampilan: 3A -> b7 -> 0F -> 9C
// Model struktural per IC, nomor pin sesuai wiring.md
// =====================================================================

// ---------- 74HC74: dual D flip-flop, positive edge, /PRE & /CLR aktif-low
module ic7474(
  input  p1_CLR1_n, p2_D1, p3_CLK1, p4_PRE1_n,
  output reg p5_Q1, output p6_Q1_n,
  output p8_Q2_n, output reg p9_Q2,
  input  p10_PRE2_n, p11_CLK2, p12_D2, p13_CLR2_n);
  assign p6_Q1_n = ~p5_Q1;
  assign p8_Q2_n = ~p9_Q2;
  always @(posedge p3_CLK1 or negedge p1_CLR1_n or negedge p4_PRE1_n)
    if (!p1_CLR1_n) p5_Q1 <= 1'b0; else if (!p4_PRE1_n) p5_Q1 <= 1'b1; else p5_Q1 <= p2_D1;
  always @(posedge p11_CLK2 or negedge p13_CLR2_n or negedge p10_PRE2_n)
    if (!p13_CLR2_n) p9_Q2 <= 1'b0; else if (!p10_PRE2_n) p9_Q2 <= 1'b1; else p9_Q2 <= p12_D2;
endmodule

// ---------- 74HC32 / 74HC08 / 74HC86: quad 2-input gate (pinout sama)
// gate1: 1,2->3  gate2: 4,5->6  gate3: 9,10->8  gate4: 12,13->11
module ic7432(input p1,p2,p4,p5,p9,p10,p12,p13, output p3,p6,p8,p11);
  or  (p3,p1,p2); or  (p6,p4,p5); or  (p8,p9,p10); or  (p11,p12,p13);
endmodule
module ic7408(input p1,p2,p4,p5,p9,p10,p12,p13, output p3,p6,p8,p11);
  and (p3,p1,p2); and (p6,p4,p5); and (p8,p9,p10); and (p11,p12,p13);
endmodule
module ic7486(input p1,p2,p4,p5,p9,p10,p12,p13, output p3,p6,p8,p11);
  xor (p3,p1,p2); xor (p6,p4,p5); xor (p8,p9,p10); xor (p11,p12,p13);
endmodule

// ---------- Rangkaian lengkap (clock 555 jadi input CLK)
// seg = {A,B,C,D,E,F,G}, aktif-high (7-seg common cathode)
module fp_rdig(input CLK, input RST_n,        // RST_n hanya untuk simulasi (/CLR); di hardware ke +5V
               output [6:0] DISP1, DISP2,
               output LED_CLK, LED_Q0, LED_Q1);
  supply1 VCC; supply0 GND;
  wire Q0, Q0n, Q1, Q1n;                       // net counter
  wire X1, X2, F1, G1, D2, E1;                 // net decoder
  wire nc3,nc6,nc8,nc11, na6,na8,na11, nx6,nx8,nx11;

  // U1 - 74HC74 counter ripple: FF1 toggle (D=Q0n), FF2 di-clock Q0n, D=Q1n
  ic7474 U1(.p1_CLR1_n(RST_n), .p2_D1(Q0n), .p3_CLK1(CLK), .p4_PRE1_n(VCC),
            .p5_Q1(Q0), .p6_Q1_n(Q0n), .p8_Q2_n(Q1n), .p9_Q2(Q1),
            .p10_PRE2_n(VCC), .p11_CLK2(Q0n), .p12_D2(Q1n), .p13_CLR2_n(RST_n));

  // U2 - 74HC32: X1=Q1+Q0n, F1=Q1+Q0, G1=Q1n+Q0, X2=Q1+Q0n
  ic7432 U2(.p1(Q1), .p2(Q0n), .p3(X1),
            .p4(Q1), .p5(Q0),  .p6(F1),
            .p9(Q1n), .p10(Q0), .p8(G1),
            .p12(Q1), .p13(Q0n), .p11(X2));

  // U3 - 74HC08: D2=Q1.Q0 (gerbang lain input ke GND)
  ic7408 U3(.p1(Q1), .p2(Q0), .p3(D2),
            .p4(GND), .p5(GND), .p6(na6), .p9(GND), .p10(GND), .p8(na8),
            .p12(GND), .p13(GND), .p11(na11));

  // U4 - 74HC86: E1=Q1 xor Q0 (gerbang lain input ke GND)
  ic7486 U4(.p1(Q1), .p2(Q0), .p3(E1),
            .p4(GND), .p5(GND), .p6(nx6), .p9(GND), .p10(GND), .p8(nx8),
            .p12(GND), .p13(GND), .p11(nx11));

  // Display 1 (digit kiri): A=X1 B=X1 C=VCC D=VCC E=E1 F=F1 G=G1
  assign DISP1 = {X1, X1, VCC, VCC, E1, F1, G1};
  // Display 2 (digit kanan): A=VCC B=Q1n C=Q1n D=D2 E=X2 F=X2 G=Q0n
  assign DISP2 = {VCC, Q1n, Q1n, D2, X2, X2, Q0n};

  // LED indikator
  assign LED_CLK = CLK;
  assign LED_Q0  = Q0;
  assign LED_Q1  = Q1;
endmodule
