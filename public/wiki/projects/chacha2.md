---
title: chacha2
categories:
  - Hardware
---

**chacha2** is the ChaCha20 stream cipher implemented in hardware, as logic
circuits in the [Digital](https://github.com/hneemann/Digital) simulator. It
follows [RFC 8439](https://www.rfc-editor.org/info/rfc8439/).

> [!NOTE]
> Work in progress.

## Circuits

| File | Contents |
|---|---|
| `quarter_round.dig` | The quarter round: add, xor and rotate on four 32-bit words |
| `state_quarter_round.dig` | A quarter round applied to four words of the state |
| `inner_block_function.dig` | One double round: four column rounds and four diagonal rounds |
| `block_function.dig` | The 20 rounds plus the final add of the input state |
| `ctrl.fsm`, `ctrl.dig` | The control unit, a state machine: `IDLE`, `GEN` (make a keystream block) and `XOR` (encrypt with it) |
| `core.dig` | Everything wired together, with the registers |

Open any of them with Digital. Most circuits have Digital test cases with
the RFC's test vectors.

## See also

- [Source code](https://github.com/hugoocoto/chacha2)
- [RFC 8439](https://www.rfc-editor.org/info/rfc8439/): ChaCha20 and Poly1305 for IETF Protocols
