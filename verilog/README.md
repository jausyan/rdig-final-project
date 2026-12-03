# Verilog FP RDIG – Counter 2-bit + decoder 7-segment (3A → b7 → 0F → 9C)

- `fp_struct.v`: model struktural per IC (74HC74, 74HC32, 74HC08, 74HC86), nomor pin sesuai `wiring.md`. Top module: `fp_rdig`.
- `tb_fp_struct.v`: testbench self-checking (clock 1 Hz pengganti NE555), cetak OK/SALAH per state dan PASS/FAIL.
- `waveform_fp_rdig.png`: hasil testbench (CLK, RST_n, Q0, Q1, DISP1, DISP2).

`RST_n` hanya untuk simulasi (setara /CLR 74HC74); di hardware /CLR diikat ke +5V.

```
iverilog -o sim fp_struct.v tb_fp_struct.v && vvp sim
```

## Sintesis RTL

- `rtl_fp_rdig.png`: skema hasil sintesis RTL (Yosys) top module `fp_rdig`.
- `rtl_stat.txt`: statistik sel: 2 DFF ($adff), 2 NOT, 3 OR, 1 AND, 1 XOR. X1 dan X2 (Q1 + Q0') digabung otomatis jadi satu OR.

```
yosys -p "read_verilog fp_struct.v; hierarchy -top fp_rdig; proc; flatten; opt; stat; show -format png -prefix rtl_fp_rdig fp_rdig"
```
