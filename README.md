<div align="center">

# 🧠 RV32I RISC-V CPU

### A single-cycle RISC-V processor built from scratch in SystemVerilog

<br>

![ISA](https://img.shields.io/badge/ISA-RV32I-blue?style=for-the-badge)
![Language](https://img.shields.io/badge/Language-SystemVerilog-orange?style=for-the-badge)
![Simulator](https://img.shields.io/badge/Sim-Vivado%20xsim%202023.2-red?style=for-the-badge)
![Design](https://img.shields.io/badge/Design-Single--Cycle-green?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Working-brightgreen?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)

<br>

[🚀 Quick Start](#-quick-start) · [🧩 Modules](#-modules) · [✅ Verification](#-verification) · [🗺️ Roadmap](#%EF%B8%8F-roadmap)

</div>

---

## 📣 The story so far

In my previous repository I posted the building blocks one by one: the immediate generator, ALU, instruction memory, data memory and register file. I said that in the future I would connect them into a full CPU.

Well, here it is. 🎉

`cpu_top` wires every block together into a working processor, and a lockstep testbench checks it against a reference model, cycle by cycle.

---

## ✨ Highlights

- 🔹 Implements the RV32I base integer instruction set
- 🔹 One instruction per clock cycle (single-cycle datapath)
- 🔹 Every block is its own module, tested on its own before integration
- 🔹 Program is loaded from a hex file through the `INIT_FILE` parameter
- 🔹 Lockstep testbench compares the CPU with a reference model
- 🔹 Runs on Vivado xsim, no FPGA board needed

---

## 🏗️ Architecture

```
          ┌────────────┐      ┌──────────────┐
  PC ───▶ │ Instr. Mem │ ───▶ │ Control Unit │
   ▲      └────────────┘      └──────────────┘
   │            │                    │
   │            ▼                    ▼
   │       ┌─────────┐        ┌────────────┐
   │       │ Imm Gen │        │  Reg File  │
   │       └─────────┘        └────────────┘
   │            │                │      │
   │            ▼                ▼      ▼
   │         ┌────────────────────────────┐
   │         │            ALU             │
   │         └────────────────────────────┘
   │            │                    │
   │            ▼                    ▼
   │     ┌────────────┐       ┌────────────┐
   └──── │  pc_next   │ ◀──── │ Branch Cmp │
         └────────────┘       └────────────┘

   ALU result ──▶ Data Mem ──▶ write-back ──▶ Reg File
```

---

## 🧩 Modules

| Module | File | What it does |
|---|---|---|
| `cpu_top` | `src/cpu_top.sv` | Top level, connects everything |
| `control_unit` | `src/control_unit.sv` | Decodes instructions, drives control signals |
| `imm_gen` | `src/imm_gen.sv` | Builds I, S, B, U and J immediates |
| `regfile` | `src/regfile.sv` | 32 x 32-bit registers, `x0` hardwired to 0 |
| `alu` | `src/alu.sv` | Arithmetic, logic and shifts |
| `branch_cmp` | `src/branch_cmp.sv` | Evaluates branch conditions |
| `pc_next` | `src/pc_next.sv` | Chooses PC+4, branch target or jump target |
| `data_mem` | `src/data_mem.sv` | Memory for loads and stores |
| `lockstep_tb` | `src/lockstep_tb.sv` | Testbench with reference model comparison |

---

## 📜 Supported instructions

<details>
<summary>Click to expand the full list</summary>

<br>

| Type | Instructions |
|---|---|
| R-type | `add` `sub` `sll` `slt` `sltu` `xor` `srl` `sra` `or` `and` |
| I-type ALU | `addi` `slti` `sltiu` `xori` `ori` `andi` `slli` `srli` `srai` |
| Loads | `lb` `lh` `lw` `lbu` `lhu` |
| Stores | `sb` `sh` `sw` |
| Branches | `beq` `bne` `blt` `bge` `bltu` `bgeu` |
| Jumps | `jal` `jalr` |
| Upper immediate | `lui` `auipc` |

</details>

---

## 🚀 Quick Start

```bash
# 1. Clone the repo
git clone https://github.com/<your-username>/<your-repo>.git
cd <your-repo>/sim

# 2. Compile
xvlog -sv ../src/*.sv

# 3. Elaborate
xelab lockstep_tb -s snap

# 4. Run
xsim snap -runall

# 5. (optional) open waveforms
xsim snap -gui
```

Set the program path with the `INIT_FILE` parameter in `cpu_top` (for example `C:/riscv/prog.hex`).

---

## ✅ Verification

The testbench runs the CPU and a reference model side by side. After every instruction it compares the PC, register writes and memory accesses, and reports any mismatch.

A successful run looks like this:

```
TB: finished after 15 cycles
$finish called at time : 175 ns
```

---

## 🗺️ Roadmap

- [x] Individual building blocks
- [x] Full single-cycle CPU (`cpu_top`)
- [x] Lockstep testbench
- [ ] More test programs for every instruction
- [ ] Self-checking PASS/FAIL summary
- [ ] Run on an FPGA board
- [ ] 5-stage pipeline with hazard handling
- [ ] CSR and M-extension

---

## 🤝 Contributing

Ideas, bug reports and pull requests are welcome. Open an issue and let's talk.

## 📄 License

Released under the MIT License.

<div align="center">

<br>

⭐ If this project helped you, consider giving it a star ⭐

</div>
