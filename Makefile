KERNEL := build/bin/kernel.elf

all: $(KERNEL)

$(KERNEL):
	gprbuild -P aster.gpr --RTS=rts -c
	ld -T linker.ld -nostdlib -static -z max-page-size=0x1000 \
		build/obj/kernel_main.o build/obj/kernel.o \
		-o $(KERNEL)

clean:
	rm -rf build
