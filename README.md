# AES-128 Encryption Core (SystemVerilog)

[![sim](https://github.com/efedemi/aes-128/actions/workflows/ci.yml/badge.svg)](https://github.com/efedemi/aes-128/actions/workflows/ci.yml)

A hardware implementation of the **AES-128 block cipher** (encryption) in
SystemVerilog — the symmetric encryption standard used everywhere from TLS to
disk encryption — **verified against the official NIST FIPS-197 test vectors.**

The core is iterative (one round per cycle, ~11 cycles per block) with the round
keys derived **on the fly**, so it stores only the 128-bit running key rather than
all eleven round keys.

## What it does

Implements the full FIPS-197 encryption path:
- **Key expansion** — RotWord, SubWord, Rcon, computed per round on the fly.
- **SubBytes** — byte substitution through the AES S-box (ROM).
- **ShiftRows** — cyclic row shifts of the state matrix.
- **MixColumns** — GF(2⁸) column mixing (skipped in the final round).
- **AddRoundKey** — XOR with the round key.

## Interface

| Signal | Dir | Width | Meaning |
|---|---|---|---|
| `clk`, `rst_n` | in | 1 | clock, async reset |
| `start` | in | 1 | pulse to begin (with `plaintext`/`key` valid) |
| `plaintext` | in | 128 | block to encrypt |
| `key` | in | 128 | 128-bit key |
| `ciphertext` | out | 128 | encrypted block |
| `done` | out | 1 | 1-cycle pulse when `ciphertext` is valid |

## Verification

The testbench runs the two canonical **NIST FIPS-197** vectors and checks the
ciphertext exactly:

```
Appendix C.1: 00112233445566778899aabbccddeeff / key 000102...0f -> 69c4e0d86a7b0430d8cdb78070b4c55a
Appendix B  : 3243f6a8885a308d313198a2e0370734 / key 2b7e...4f3c -> 3925841d02dc09fbdc118597196a0b32
```

```bash
iverilog -g2012 -o sim.out rtl/aes128.sv tb/aes128_tb.sv
vvp sim.out          # 2/2 vectors match the standard
```

## Design notes

- **On-the-fly key schedule.** Each round derives the next round key from the
  current one, so the design holds a single 128-bit key register instead of the
  full 176-byte expanded key — a real area saving.
- **GF(2⁸) arithmetic.** MixColumns multiplies by 2 via `xtime` (a shift and a
  conditional XOR with `0x1b`, the AES reduction polynomial); multiply-by-3 is
  `xtime(b) ^ b`.
- **Column-major state.** The 128-bit block is treated as a 4×4 byte matrix in
  column-major order; ShiftRows is a fixed byte permutation on that layout.
- **S-box as ROM.** The 256-byte substitution table is a small ROM, shared by
  both SubBytes and the key schedule's SubWord.
- **Iterative vs. unrolled.** One round per cycle keeps the area small; unrolling
  all ten rounds would raise throughput to one block per cycle at a large area
  cost — a classic throughput/area trade-off.

---
*Built by Efe Demir.*
