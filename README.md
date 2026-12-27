# Aster OS
An experimental, bare-metal **x86_64 operating system kernel** written from scratch in **Ada 2022**.

Aster OS boots into 64-bit Long Mode via the Limine v8+ bootloader on a custom Zero-Footprint (ZFP) Ada runtime, providing serial logging, a graphical linear framebuffer console, hardware interrupt handling, physical memory management, and an interactive shell.

---

## Features
* **Freestanding Ada 2022 Runtime (`rts/`)**
  * Custom Zero-Footprint (ZFP) runtime linked into a higher-half ELF kernel at `0xffffffff80000000`.
  * No standard OS dependencies, tasking, exception propagation, or secondary stack.
* **Boot & CPU Setup (`src/limine.ads`, `src/gdt.*`, `src/idt.*`)**
  * Limine v8+ protocol integration (UEFI/BIOS compatible) with direct 64-bit Long Mode entry.
  * Custom 3-entry 64-bit GDT (Null, Kernel Code `0x08`, Kernel Data `0x10`).
  * 256-entry 64-bit IDT with assembly ISR/IRQ stubs (`src/isr.s`) and a CPU exception handler (`#DE` Divide-by-Zero).
* **Hardware & I/O Drivers**
  * **Port I/O (`src/io.*`)**: Strongly-typed `In_8` / `Out_8` using `System.Machine_Code.Asm`.
  * **Serial (`src/serial.*`)**: COM1 (`0x3F8`) UART driver for host console debugging via `-serial stdio`.
  * **PIT Timer (`src/timer.*`)**: 100 Hz system tick counter on `IRQ0` (vector `32`) for uptime tracking.
  * **PS/2 Keyboard (`src/keyboard.*`)**: `IRQ1` (vector `33`) scancode-to-ASCII decoder backed by a modular 64-byte ring buffer.
  * **8259 PIC (`src/pic.*`)**: Remapped IRQs (`IRQ0–7` → `32–39`, `IRQ8–15` → `40–47`) with clean EOI signaling.
* **Framebuffer Console (`src/console.*`, `src/font.ads`)**
  * 32-bit RGB linear framebuffer pixel driver with custom foreground/background colors.
  * 8x8 printable ASCII bitmap font rendered with Ada binary/hex literals.
  * Cursor tracking, newline handling, line scrolling, and decimal integer output (`Put_Dec`).
* **Physical Memory (`src/mem.*`)**
  * Parses Limine's physical memory map to compute total usable RAM.
  * Includes a 16-byte-aligned bump allocator over the largest usable memory region.
* **Interactive Shell (`src/shell.*`)**
  * Interactive `aster> ` prompt with command echoing and backspace buffer editing.

### Shell Commands

| Command | Description |
| :--- | :--- |
| `help` | List available commands |
| `info` | Display kernel information |
| `clear` | Clear the framebuffer console |
| `echo <text>` | Print `<text>` to the console |
| `uptime` | Show system uptime in seconds (from the 100 Hz PIT) |
| `mem` | Show total usable RAM and bump-allocator bytes used |
| `reboot` | Trigger a hardware reset via the PS/2 controller (`0x64`) |
| `exit` | Exit the shell and halt the CPU |

---

## Why Ada 2022 for OS Dev?
Aster OS maps low-level kernel concepts directly to Ada's built-in hardware-oriented features—avoiding C headers and error-prone pointer math:

* **Record Representation Clauses** for exact, compiler-verified bit layouts of Limine structs, GDT entries, and IDT gates.
* **`Address` Aspects & `Import`** to overlay typed variables directly onto hardware/MMIO memory (e.g., framebuffer pixels and Limine response structs).
* **`System.Machine_Code.Asm`** with strongly-typed `'Asm_Input` / `'Asm_Output` constraints for port I/O and descriptor loads (`lgdt`, `lidt`).
* **Modular Types (`mod 64`)** for lock-free ring buffer indices that wrap safely without manual bitmasking.
* **Procedure Overloading & Bounded Strings** (`Put`, `Put_Line`) without null-terminator overhead.

---

## Project Structure
```text
AsterOS/
├── aster.gpr          # gprbuild project configuration (-gnat2022, -mno-red-zone, -mcmodel=kernel)
├── linker.ld          # Higher-half linker script (0xffffffff80000000) with .requests section
├── limine.conf        # Limine bootloader configuration
├── Makefile           # Build, ISO packaging (xorriso), and QEMU run targets
├── rts/               # Custom Zero-Footprint (ZFP) Ada runtime
└── src/
    ├── kernel_main.*  # C-exported kernel_main entry point
    ├── kernel.adb     # Kernel initialization sequence
    ├── limine.ads     # Limine protocol requests & responses
    ├── io.*           # x86_64 port I/O
    ├── serial.*       # COM1 serial driver
    ├── console.*      # 32-bit linear framebuffer text console
    ├── font.ads       # 8x8 bitmap ASCII font
    ├── gdt.*          # 64-bit Global Descriptor Table
    ├── idt.*          # 64-bit Interrupt Descriptor Table
    ├── isr.s          # Minimal assembly stubs for #DE, IRQ0, and IRQ1
    ├── interrupts.*   # CPU exception handlers
    ├── pic.*          # 8259 PIC remapping and EOI
    ├── timer.*        # 100 Hz PIT timer driver
    ├── keyboard.*     # PS/2 keyboard driver with ring buffer
    ├── mem.*          # Limine memmap parser & bump allocator
    └── shell.*        # Interactive shell
```

---

## Build & Run
### Prerequisites
On Arch / CachyOS:
```bash
sudo pacman -S gcc-ada gprbuild qemu-system-x86 xorriso mtools
```

Make sure the `limine/` directory (containing `limine-bios.sys`, `limine-bios-cd.bin`, `limine-uefi-cd.bin`, and the `limine` CLI binary) is present in the project root.

### Commands
```bash
make        # Compile Ada/ASM, link kernel.elf, and build bootable build/aster.iso
make run    # Build and boot Aster OS in QEMU with serial output on stdio
make clean  # Remove build artifacts
```

---

## Contributing
Contributions are welcome! Please fork the repository, make your changes, and submit a pull request. For major changes, please open an issue first to discuss what you would like to change.

---

## License
This project is created and maintained by [@AaryanKhClasses](https://github.com/AaryanKhClasses) and is licensed under the GNU General Public License v3.0 (GPL-3.0). See the [LICENSE](LICENSE) file for details.
