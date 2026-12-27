KERNEL := build/bin/kernel.elf
ISO    := build/aster.iso

all: $(ISO)

$(KERNEL): $(wildcard src/*.adb src/*.ads src/*.s) aster.gpr linker.ld Makefile
	gprbuild -P aster.gpr --RTS=rts -c -b
	as src/isr.s -o build/obj/isr.o
	as src/memcmp.s -o build/obj/memcmp.o
	ld -T linker.ld -nostdlib -static -z max-page-size=0x1000 \
		build/obj/kernel_main.o \
		build/obj/kernel.o build/obj/limine.o \
		build/obj/last_chance_handler.o \
		build/obj/io.o build/obj/serial.o build/obj/console.o \
		build/obj/gdt.o build/obj/idt.o \
		build/obj/isr.o build/obj/memcmp.o build/obj/interrupts.o build/obj/pic.o \
		build/obj/timer.o build/obj/keyboard.o build/obj/mem.o build/obj/shell.o \
		-o $(KERNEL)

$(ISO): $(KERNEL) limine.conf
	rm -rf iso_root/boot
	mkdir -p iso_root/boot/limine
	cp $(KERNEL) iso_root/boot/kernel.elf
	cp limine.conf iso_root/boot/limine/limine.conf
	cp limine/limine-bios.sys limine/limine-bios-cd.bin limine/limine-uefi-cd.bin iso_root/boot/limine/
	xorriso -as mkisofs -R -r -J -b boot/limine/limine-bios-cd.bin \
		-no-emul-boot -boot-load-size 4 -boot-info-table -hfsplus \
		-apm-block-size 2048 --efi-boot boot/limine/limine-uefi-cd.bin \
		-efi-boot-part --efi-boot-image --protective-msdos-label \
		iso_root -o $(ISO)
	./limine/limine bios-install $(ISO)

run: $(ISO)
	qemu-system-x86_64 -cdrom $(ISO) -m 256M -serial stdio -no-reboot -no-shutdown

clean:
	rm -rf build iso_root/boot
