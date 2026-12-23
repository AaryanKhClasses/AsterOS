.global isr0
.extern ada_exception_handler

isr0:
    cli
    mov $0, %rdi
    call ada_exception_handler
1:
    hlt
    jmp 1b
