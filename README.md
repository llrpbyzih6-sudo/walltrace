# Walltrace

MoonBit library for checking pixel coverage on a rectangular video wall. Local prototype under Apache-2.0. The test fixtures use invented dimensions and tile positions. No connection to physical screens or manufacturer software is required.

Run `moon test --target wasm-gc` and `moon test --target js` with a recent MoonBit toolchain. Each rectangular panel owns pixels from its top-left corner up to but excluding its right and bottom edges. The coverage totals count distinct pixels. Reported owners are zero-based indices into the original list.

This project uses OpenAI Codex for implementation and testing.
