# Wiring Guide – pin-by-pin (see `wiring_diagram.svg` / `.png`)

Use **74HC** ICs (74HC74, 74HC32, 74HC08, 74HC86) + NE555 + 7805 (Scenario iii).
Every IC: **VCC (pin 14) → +5V, GND (pin 7) → GND**, 0.1 µF cap across VCC–GND.

## Nets (wire names)

| Net | Source | Goes to |
|---|---|---|
| CLK | 555 pin 3 | 74HC74 pin 3, clock LED |
| Q0 | 74HC74 pin 5 | U2 pins 5, 10 · U3 pin 2 · U4 pin 2 · LED Q0 |
| Q0n | 74HC74 pin 6 | 74HC74 pins 2, 11 · U2 pins 2, 13 · Display 2 seg G |
| Q1 | 74HC74 pin 9 | U2 pins 1, 4, 12 · U3 pin 1 · U4 pin 1 · LED Q1 |
| Q1n | 74HC74 pin 8 | 74HC74 pin 12 · U2 pin 9 · Display 2 seg B and C |
| X1 | U2 pin 3 | Display 1 seg A, B |
| X2 | U2 pin 11 | Display 2 seg E, F |
| F1 | U2 pin 6 | Display 1 seg F |
| G1 | U2 pin 8 | Display 1 seg G |
| D2 | U3 pin 3 | Display 2 seg D |
| E1 | U4 pin 3 | Display 1 seg E |

## 1. Power (block 1)
| From | To |
|---|---|
| Adapter + (9–12 V DC) | 1N4007 anode → cathode → 7805 pin 1 (IN) |
| Adapter − | GND rail |
| 7805 pin 2 | GND rail |
| 7805 pin 3 (OUT) | +5V rail |
| 0.33 µF | 7805 pin 1 ↔ GND |
| 0.1 µF (+100 µF) | 7805 pin 3 ↔ GND |
| Power LED | +5V → 470 Ω → LED anode, cathode → GND |

7805 (TO-220, text facing you): left = IN, middle = GND, right = OUT.

## 2. Clock – NE555 (block 2)
| 555 pin | Connect to |
|---|---|
| 1 GND | GND |
| 2 TRIG | pin 6 (jumper) |
| 3 OUT | **CLK**; also → 330 Ω → LED → GND |
| 4 RESET | +5V |
| 5 CTRL | 10 nF → GND |
| 6 THR | pin 2, C1 (+) 10 µF, and one end of the Rb chain |
| 7 DIS | Ra 1 kΩ to +5V, and the other end of the Rb chain |
| 8 VCC | +5V |

Rb chain = 10 kΩ in series with RV1 (50k pot, use wiper + one end), between pins 7 and 6. C1 − → GND.
f ≈ 1.44 / ((Ra + 2·Rb)·C1) → ≈ 6.9 Hz (pot at 0) … ≈ 1.2 Hz (pot at 50 k). Turn the pot to slow so the digits are readable.

## 3. Counter – 74HC74 (block 3, "U1")
| Pin | Name | Connect to |
|---|---|---|
| 1 | /1CLR | +5V |
| 2 | 1D | pin 6 (Q0n) |
| 3 | 1CLK | **CLK** |
| 4 | /1PRE | +5V |
| 5 | 1Q | **Q0** |
| 6 | /1Q | **Q0n** |
| 7 | GND | GND |
| 8 | /2Q | **Q1n** |
| 9 | 2Q | **Q1** |
| 10 | /2PRE | +5V |
| 11 | 2CLK | pin 6 (Q0n) |
| 12 | 2D | pin 8 (Q1n) |
| 13 | /2CLR | +5V |
| 14 | VCC | +5V |

## 4. Decoder gates
**U2 – 74HC32 (OR)**
| Pin | Connect to | Pin | Connect to |
|---|---|---|---|
| 1 | Q1 | 8 | **G1** (out gate 3) |
| 2 | Q0n | 9 | Q1n |
| 3 | **X1** (out gate 1) | 10 | Q0 |
| 4 | Q1 | 11 | **X2** (out gate 4) |
| 5 | Q0 | 12 | Q1 |
| 6 | **F1** (out gate 2) | 13 | Q0n |
| 7 | GND | 14 | +5V |

**U3 – 74HC08 (AND):** pin 1 = Q1, pin 2 = Q0, pin 3 = **D2**. Pins 4, 5, 9, 10, 12, 13 → GND. Pins 6, 8, 11 open. Pin 7 GND, pin 14 +5V.

**U4 – 74HC86 (XOR):** pin 1 = Q1, pin 2 = Q0, pin 3 = **E1**. Pins 4, 5, 9, 10, 12, 13 → GND. Pins 6, 8, 11 open. Pin 7 GND, pin 14 +5V.

## 5. Displays (common cathode, 5161AS-type)
Pins: **A=7, B=6, C=4, D=2, E=1, F=9, G=10, COM=3 and 8, DP=5 (open)**. COM → GND. Each segment: signal → **470 Ω** → pin.

| Segment | Display 1 signal | Display 2 signal |
|---|---|---|
| A | X1 | +5V |
| B | X1 | Q1n |
| C | +5V | Q1n |
| D | +5V | D2 |
| E | E1 | X2 |
| F | F1 | X2 |
| G | G1 | Q0n |

## 6. LED indicators (required: one per sub-block)
Power LED (+5V), Clock LED (CLK), Q0 LED, Q1 LED: each signal → 330/470 Ω → LED anode, cathode → GND.

## 7. Test checklist
1. Power only: measure +5.0 V at 7805 out and at VCC of every IC, before inserting ICs.
2. Clock LED blinks; the pot changes the speed.
3. Q0 LED toggles every pulse, Q1 LED every 2 pulses (ripple up-counter 00→01→10→11).
4. Displays show, in order: **3A → B7 → 0F → 9C**.
5. If wrong: check Q0n/Q1n swaps first (pins 6 ↔ 5, 8 ↔ 9), then display pin mapping.
