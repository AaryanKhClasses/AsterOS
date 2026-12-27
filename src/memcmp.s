.global memcmp
.type memcmp, @function

memcmp:
    test %rdx, %rdx
    je .Lmemcmp_equal
.Lmemcmp_loop:
    movzbl (%rdi), %eax
    movzbl (%rsi), %ecx
    subl %ecx, %eax
    jne .Lmemcmp_done
    inc %rdi
    inc %rsi
    dec %rdx
    jne .Lmemcmp_loop
.Lmemcmp_equal:
    xorl %eax, %eax
.Lmemcmp_done:
    ret
.size memcmp, .-memcmp
