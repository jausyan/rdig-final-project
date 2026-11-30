# Plan – Final Project RDIG Gasal 2026/2027

**Judul:** Rangkaian Decoder 7-Segment Berbasis Counter 2-Bit Flip-Flop untuk Menampilkan **3A, B7, 0F, 9C**

Sources: `ref/GUIDEBOOK.pdf`, `ref/SIMULATION.png`, `ref/SCHEMATIC.SVG` (example circuit, drawn in Proteus).

---

## 0. Key dates (guidebook §2.1, §2.3d)

| What | When |
|---|---|
| Asistensi (design/sim, Verilog, breadboard, synthesis/TB, soldering) | 27 Nov – 4 Dec 2026 (all members must attend) |
| Reschedule presentation deadline | 4 Dec 23:59 |
| **Upload deliverables** (sim video, Verilog, RTL synthesis, soldering video) | **5 Dec 07:00** – late = −60% |
| Presentation + submit report ("pembukuan") | 5–6 Dec, B401 / A108 |

After uploading, the circuit must NOT change; the soldered board shown must equal the video (else −50%).

---

## 1. What the example circuit actually does (verified)

Example = 2-bit **asynchronous (ripple) up-counter** → gates → **two common-cathode 7-segment displays** (active-high segments).

- **Clock:** NE555 astable (C1 = 10 µF, RV1 = 50k pot, LED D3 via 220 Ω).
- **Counter:** 7474 (U5:A, U5:B). `D0 = Q0'`, `D1 = Q1'` (each FF toggles). FF1 clocked by `Q0'`. PRE/CLR tied to +5 V. LEDs D4/D5 show Q0/Q1.
- **Decoder:** 7432 (OR), 7408 (AND), 74LS32 (OR), plus direct wires/+5 V.

I re-derived its outputs from the schematic (`scratchpad/sim.py`):

| Q1Q0 | Display 1 | Display 2 |
|---|---|---|
| 00 | 7 | 4 |
| 01 | 5 | 8 |
| 10 | C | 0 |
| 11 | 9 | C |

So the **example outputs `74 → 58 → C0 → 9C`**. Only the last state (9C) already matches our task. Everything in the decoder section must be replaced.
The counter, clock, LEDs and wiring style can stay.

Example equations (for reference – we are replacing these):
`B1 = Q0'Q1' + Q1Q0, C1 = Q0 + Q1', D1 = F1 = Q0 + Q1, E1 = Q1Q0', G1 = Q0, A1 = 1,`
`B2 = C2 = Q0' + Q1', A2 = D2 = E2 = Q0 + Q1, F2 = 1, G2 = Q1'`

---

## 2. Our target & new decoder (verified in script – all 4 states match)

Segment layout: A top, B top-right, C bottom-right, D bottom, E bottom-left, F top-left, G middle.
`3 = ABCDG`, `b = CDEFG` (lowercase b; "B" on 7-seg), `0 = ABCDEF`, `9 = ABCDFG`, `A = ABCEFG`, `7 = ABC`, `F = AEFG`, `C = ADEF`.

State order = counter order: `00 → 01 → 10 → 11 → 00` ⇒ **3A → B7 → 0F → 9C**

### Truth table (Q1 Q0 → segments A B C D E F G)

| Q1Q0 | Disp 1 | A1 B1 C1 D1 E1 F1 G1 | Disp 2 | A2 B2 C2 D2 E2 F2 G2 |
|---|---|---|---|---|
| 00 | 3 | 1 1 1 1 0 0 1 | A | 1 1 1 0 1 1 1 |
| 01 | b | 0 0 1 1 1 1 1 | 7 | 1 1 1 0 0 0 0 |
| 10 | 0 | 1 1 1 1 1 1 0 | F | 1 0 0 0 1 1 1 |
| 11 | 9 | 1 1 1 1 0 1 1 | C | 1 0 0 1 1 1 0 |

### Simplified Boolean equations (K-maps are 2×2, so each is a 1-step group)

| Display 1 | Equation | Display 2 | Equation |
|---|---|---|---|
| A1 | `Q1 + Q0'` | A2 | `1` |
| B1 | `Q1 + Q0'` | B2 | `Q1'` |
| C1 | `1` | C2 | `Q1'` |
| D1 | `1` | D2 | `Q1·Q0` |
| E1 | `Q1 ⊕ Q0` | E2 | `Q1 + Q0'` |
| F1 | `Q1 + Q0` | F2 | `Q1 + Q0'` |
| G1 | `Q1' + Q0` | G2 | `Q0'` |

Shared signal `X = Q1 + Q0'` drives A1, B1, E2, F2 (one OR gate, fan-out 4).

### Gate/IC list

| IC | Qty | Use |
|---|---|---|
| 7474 (dual D-FF) | 1 | counter Q0, Q1 (and Q0', Q1') |
| 7432 (quad OR) | 1 | `X = Q1+Q0'` (2 copies, to share the segment current), `F1 = Q1+Q0`, `G1 = Q1'+Q0` (all 4 gates) |
| 7408 (quad AND) | 1 | `D2 = Q1·Q0` (1 of 4) |
| 7486 (quad XOR) | 1 | `E1 = Q1⊕Q0` (1 of 4) |
| NE555 | 1 | clock |
| 7805 (or LM7805) | 1 | 5 V regulator (+ 0.33 µF in / 0.1 µF out caps) |
| 7-seg common-cathode ×2 | 2 | display |
| R 470 Ω | 14 | one per segment pin (330 Ω if too dim) |
| R 330/470 Ω + LED | 4 | power, clock, Q0, Q1 indicators |

Constant-ON segments (C1, D1, A2): wire to +5 V **through 470 Ω**.
Direct signals (B2, C2 = Q1'; G2 = Q0'): take straight from the 7474 Q' pins (via 470 Ω).

### State diagram / state table (guidebook requires both)

```
 [00]──►[01]──►[10]──►[11]──┐
  ▲                         │
  └─────────────────────────┘      (each clock pulse = next state)
```

| Present Q1Q0 | Next Q1Q0 | D1 | D0 | Display |
|---|---|---|---|---|
| 00 | 01 | 0 | 1 | 3A |
| 01 | 10 | 1 | 0 | B7 |
| 10 | 11 | 1 | 1 | 0F |
| 11 | 00 | 0 | 0 | 9C |

Synchronous form: `D0 = Q0'`, `D1 = Q1 ⊕ Q0`. The example uses the ripple form (`D1 = Q1'`, clocked by `Q0'`). Both give the same sequence.

---

## 3. Step-by-step: turn the example into our project

### Step A – Keep as-is
- 555 clock block (U4, C1, RV1, R3, D3).
- 7474 counter (U5:A/B), LEDs D4/D5 + R1/R4.
- 7-seg displays and ground.

### Step B – Edit the decoder (in Proteus / Tinkercad)
1. Delete: U3:C, U3:D, U7:A, U1:A (AND for E1) and the old OR connections.
2. **U6:A** (7432): inputs `Q1`, `Q'0` → output `X1` → A1, B1. A 4th OR gate (`Q1`, `Q'0`) → `X2` → E2, F2.
3. **U6:B** (7432): inputs `Q0`, `Q1` → F1.
4. **U6:C** (7432): inputs `Q'1`, `Q0` → G1.
5. **7408 gate**: `Q1`, `Q0` → D2.
6. **7486 gate**: `Q1`, `Q0` → E1.
7. Wire `Q'1` → B2, C2; `Q'0` → G2.
8. Wire `+5V` → C1, D1, A2 (each through its own 470 Ω).
9. Remove old direct feeds (G1 ← Q0, F2 ← 5 V, A1 ← 5 V).
10. Run the simulation; read the displays at each clock step: **3A → B7 → 0F → 9C**.

### Step C – Fix things I found in the example (check list)

| # | Issue | Fix |
|---|---|---|
| 1 | A1 and F2 are wired straight to +5 V with no resistor (burns segments in hardware) | Put 470 Ω on every segment line |
| 2 | Only G1 and G2 have resistors, all others are driven directly | Add 470 Ω per segment |
| 3 | Standard TTL (7408/7432/7486) outputs can only source ~0.4 mA → segments will be very dim in hardware | Use 74HC08/32/86 (can source ~4–8 mA), or 74LS + transistor driver |
| 4 | **No power-regulator section / no power LED** → violates "LED indicator on each sub-part" (−10) | Add 7805 + LED + resistor |
| 5 | No scenario stated | Declare **Scenario iii**: 7474 FF, **555 clock**, **linear regulator (7805)** |
| 6 | Ripple counter = brief glitch states (e.g. 01→10 passes 00) | Harmless on LED display; mention it in the report. Use the synchronous form if the glitches are visible |
| 7 | PRE/CLR tied to 5 V → power-up state random | Fine (any state is valid), or add RC reset if a fixed start is wanted |
| 8 | Example is a Proteus screenshot | Guidebook requires **Tinkercad** simulation (no breadboard in the Tinkercad sim), see below |

---

## 4. Deliverables checklist (guidebook §2.4)

### Design + simulation + breadboard (10%)
- [ ] IC list (table above)
- [ ] Truth table, K-map, Boolean equations (§2)
- [ ] State diagram + state table (§2)
- [ ] **Tinkercad** full circuit simulation (no breadboard in the sim) + video
- [ ] Breadboard version (multiple boards OK if they share one power supply). Bring it only if the final hardware fails.

### Verilog + synthesis (10%)
- [ ] Verilog code that matches the circuit logic
- [ ] Testbench code + testbench result (waveform showing 3A, B7, 0F, 9C)
- [ ] RTL synthesis screenshot (e.g. Sandbox Chip Peruri)

Starter Verilog (matches the ripple counter + decoder above):

```verilog
module dff(input clk, d, output reg q);
  initial q = 0;
  always @(posedge clk) q <= d;
endmodule

module fp_counter_decoder(input clk,
  output [6:0] seg1, seg2);          // {a,b,c,d,e,f,g}
  wire q0, q1, nq0 = ~q0, nq1 = ~q1;
  dff ff0(clk, nq0, q0);
  dff ff1(nq0, nq1, q1);             // clocked by Q0' (ripple), as in the example
  wire x = q1 | nq0;
  assign seg1 = {x, x, 1'b1, 1'b1, q1 ^ q0, q1 | q0, nq1 | q0};
  assign seg2 = {1'b1, nq1, nq1, q1 & q0, x, x, nq0};
endmodule
```

### Hardware final (80%)
- [ ] Soldered on PCB (self-etched/hand-made – **no PCB printing service**)
- [ ] 3 main blocks: **power supply (7805, wall adapter)**, **clock (555)**, **FF counter (7474)**
- [ ] LED indicator on every sub-block (power, clock, Q0, Q1)
- [ ] No battery, no USB/laptop/Arduino power, no joki
- [ ] Record the soldering video; do not touch the board after uploading

### Report + presentation
- [ ] Report follows the template, margins alternate (p1: L4 T3 R3 B3; p2: L3 T3 R4 B3; repeat), A4, tape-bound + mica
- [ ] Cover from the Figma template (printed A4 borderless)
- [ ] PPT (readable fonts), laptop charged, HDMI converter if needed
- [ ] All members present on time (understanding of concepts = 50% of presentation)

---

## 5. Suggested work order

1. Update the schematic (Step B/C) → check 3A, B7, 0F, 9C in the sim.
2. Rebuild in **Tinkercad** (no breadboard) → record the video.
3. Write the Verilog + testbench → synthesize → screenshot.
4. Asistensi: design/sim check → Verilog check.
5. Breadboard test, then fix the dim-segment and resistor issues.
6. Solder PCB → record the video → asistensi soldering check.
7. Upload everything before 5 Dec 07:00 → write the report → prepare the PPT.

## 6. Open questions for the team
- Which scenario do we declare? (Suggested: **iii**.)
- 74HC or 74LS family? (74HC recommended for LED drive; mixed with 7474 OK at 5 V.)
- Ripple (as in the example) or synchronous counter?
- Does Tinkercad have every IC we need (7474, 7432, 7408, 7486, 555)? If not, use its closest equivalents and note it in the report.

## 7. Wiring
Simple wiring scheme: `wiring_scheme.svg` / `.png`. Pin-by-pin tables: `wiring.md`. IC-pin version: `wiring_diagram.svg`.
