# Verilog Final Project RDIG

Counter 2 bit (74HC74) dengan decoder 7 segment. Tampilan berurutan 3A, b7, 0F, 9C lalu kembali lagi ke 3A.

## File

- `fp_struct.v` : kode Verilog, dibuat per IC (74HC74, 74HC32, 74HC08, 74HC86) dengan nomor pin sesuai wiring. Top module `fp_rdig`.
- `tb_fp_struct.v` : testbench, clock 1 Hz sebagai pengganti NE555. Setiap state dicek, hasilnya OK atau SALAH.
- `waveform_fp_rdig.png` : waveform hasil testbench.
- `rtl_fp_rdig.png` : skema hasil sintesis RTL.
- `rtl_stat.txt` : jumlah sel hasil sintesis (2 DFF, 2 NOT, 3 OR, 1 AND, 1 XOR).

RST_n hanya dipakai di simulasi supaya counter mulai dari 00. Di hardware pin CLR 74HC74 tetap ke VCC.

Pada hasil sintesis OR hanya ada 3 karena X1 dan X2 persamaannya sama (Q1 + Q0'), jadi digabung oleh tool.

## Cara menjalankan

Simulasi (Icarus Verilog):

```
iverilog -o sim fp_struct.v tb_fp_struct.v
vvp sim
gtkwave fp_rdig.vcd
```

Sintesis (Yosys):

```
yosys -p "read_verilog fp_struct.v; hierarchy -top fp_rdig; proc; flatten; opt; stat; show -format png -prefix rtl_fp_rdig fp_rdig"
```
