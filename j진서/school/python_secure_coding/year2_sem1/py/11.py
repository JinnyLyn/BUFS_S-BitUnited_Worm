def is_prime(n):
    if n <= 1:
        return False
    if n <= 3:
        return True
    if n % 2 == 0 or n % 3 == 0:
        return False

    i = 5
    while i * i <= n:
        if n % i == 0 or n % (i + 2) == 0:
            return False
        i += 6
    return True

def sum_prime(s, e):
    total = 0
    for i in range(s, e + 1):
        if is_prime(i):
            total += i
    return total

if __name__ == "__main__":
    print("a 부터 b까지의 수 중 소수의 합을 구합니다.")
    while True:
        start = input("a를 입력하시오: ")
        end = input("b를 입력하시오: ")
        try:
            start = int(start)
            end = int(end)
            break
        except ValueError:
            print("[!] 자연수만 입력해주세요 [!]\n")

    result = sum_prime(start, end)
    print(f"{start}부터 {end}까지의 수 중 소수의 합은 {result}입니다.")
