# Simplified 8-bit Microprocessor in VHDL

This project implements a simplified 8-bit microprocessor in VHDL. The design was developed and successfully simulated in EDA Playground using a modular RTL approach, integrating an ALU, internal registers, a bidirectional data bus interface, RAM memory, a finite state machine control unit, a top-level structural design, and a functional testbench.

The processor executes a small accumulator-based instruction set with memory access, arithmetic and logic operations, conditional branching, unconditional jump, and no-operation execution.

## Project Structure

```text
simplified-microprocessor-vhdl/
│
├── README.md
│
├── src/
│   ├── alu.vhd
│   ├── regis.vhd
│   ├── bus_if.vhd
│   ├── ram.vhd
│   ├── control_unit.vhd
│   └── design.vhd
│
└── tb/
    └── testbench.vhd
```

## Architecture Overview

The processor uses an 8-bit datapath and a shared data bus between the processor core and RAM. The program counter provides the memory address for instruction fetch, the instruction register stores the opcode, the operand register stores the second instruction byte, and the accumulator is used as the main working register for ALU and memory operations.

The general execution flow is:

1. The program counter points to the next instruction address.
2. The opcode is fetched from RAM and stored in the instruction register.
3. For two-byte instructions, the operand byte is fetched and stored in the operand register.
4. The control unit selects the corresponding execution state.
5. The accumulator, RAM, ALU, and program counter are updated according to the instruction.

## VHDL Modules

### `alu.vhd`

Implements a combinational 8-bit ALU. It receives the accumulator value, the data read from RAM, and a 2-bit selector from the control unit.

| Selector | Operation |
| -------- | --------- |
| `00`     | AND       |
| `01`     | ADD       |
| `10`     | SUB       |

The ALU also generates a zero flag when the result is equal to zero.

### `regis.vhd`

Implements a reusable generic register with asynchronous reset and synchronous load on the rising clock edge.

It is instantiated in the top-level design as:

| Register | Width | Purpose             |
| -------- | ----: | ------------------- |
| `REG_A`  | 8-bit | Accumulator         |
| `REG_PC` | 8-bit | Program counter     |
| `REG_IR` | 3-bit | Instruction opcode  |
| `REG_OP` | 8-bit | Instruction operand |

### `bus_if.vhd`

Implements the processor-side interface to the shared 8-bit data bus.

When the processor reads from memory, the bus interface releases the bus using high impedance. When the processor writes to memory, it drives the bus with the accumulator value. This avoids contention between the processor and RAM.

### `ram.vhd`

Implements a 256 x 8-bit RAM with an 8-bit address bus and an 8-bit bidirectional data bus.

The RAM supports:

* synchronous write operations,
* asynchronous read behavior,
* normal read/write access through the processor bus,
* a dedicated initialization interface used only by the testbench.

The initialization interface is used to preload program instructions and data before the processor is released from reset.

### `control_unit.vhd`

Implements the processor control logic as a Moore-style finite state machine. It generates the memory address, read/write control, ALU operation selector, register load signals, program counter updates, and debug state outputs.

FSM states:

| State      | Purpose                                          |
| ---------- | ------------------------------------------------ |
| `inicial`  | Startup/reset state                              |
| `busqueda` | Fetch opcode from RAM using `PC`                 |
| `ejec`     | Fetch operand byte and resolve jump instructions |
| `ldaxx`    | Execute `LD A, (xx)`                             |
| `ldxxa`    | Execute `LD (xx), A`                             |
| `anda`     | Execute `AND A, (xx)`                            |
| `adda`     | Execute `ADD A, (xx)`                            |
| `suba`     | Execute `SUB A, (xx)`                            |

The FSM starts in `inicial`, moves to `busqueda`, and then either remains in fetch for `NOP` or enters `ejec` for two-byte instructions. In `ejec`, the control unit captures the operand and handles `JZ` or `JMP` when needed. Memory and ALU instructions continue to their specific execution state and then return to `busqueda`.

### `design.vhd`

This is the top-level structural module. It connects the ALU, registers, bus interface, and control unit into a complete processor datapath.

Main connections:

* the accumulator feeds the ALU and the write side of the bus,
* the program counter drives instruction and operand fetch addresses,
* the instruction register provides the opcode to the control unit,
* the operand register stores the `xx` address used by memory instructions,
* the control unit coordinates register loading, ALU selection, RAM addressing, and bus direction.

### `testbench.vhd`

The testbench verifies the complete system by instantiating the processor top-level design and RAM. It generates a 10 ns clock, keeps the processor in reset during memory initialization, and uses a synchronous write procedure to preload RAM with program instructions and data.

After initialization, the testbench disables the initialization interface, releases reset, and lets the processor execute the loaded program. The simulation is then stopped with `std.env.stop`.

Since the testbench uses `std.env.stop`, the simulation should be run with VHDL-2008 enabled.

## Instruction Set

| Opcode | Instruction   | Description                                              |
| ------ | ------------- | -------------------------------------------------------- |
| `000`  | `LD A, (xx)`  | Loads the accumulator from memory address `xx`           |
| `001`  | `LD (xx), A`  | Stores the accumulator into memory address `xx`          |
| `010`  | `AND A, (xx)` | Performs bitwise AND between accumulator and memory data |
| `011`  | `ADD A, (xx)` | Adds memory data to the accumulator                      |
| `100`  | `SUB A, (xx)` | Subtracts memory data from the accumulator               |
| `101`  | `JZ xx`       | Jumps to address `xx` if the accumulator is zero         |
| `110`  | `JMP xx`      | Jumps unconditionally to address `xx`                    |
| `111`  | `NOP`         | No operation                                             |

## Program Loaded by the Testbench

```text
LD A, (10)
ADD A, (11)
SUB A, (12)
AND A, (13)
JZ 0C
JMP 0E
LD (14), A
NOP
NOP
```

Initial data memory:

| Address | Value |
| ------- | ----- |
| `10`    | `05`  |
| `11`    | `03`  |
| `12`    | `01`  |
| `13`    | `FF`  |
| `14`    | `00`  |

This program was selected to verify memory reads, ALU operations, conditional branching, unconditional jump, and memory write behavior.

## EDA Playground Configuration

The project was developed and successfully simulated in EDA Playground using the following configuration:

| Setting         | Value                 |
| --------------- | --------------------- |
| Language        | VHDL                  |
| Simulator       | GHDL                  |
| VHDL standard   | VHDL-2008             |
| Top entity      | `testbench`           |
| Libraries       | None                  |
| Waveform viewer | EPWave                |
| EPWave option   | Open EPWave after run |

## Results

The waveform results verified the correct integration of the processor modules. The simulation confirmed opcode fetch through the program counter, operand capture during execution, accumulator updates for load and ALU instructions, RAM read/write behavior through the shared data bus, conditional and unconditional program counter updates, and correct control unit state transitions.
