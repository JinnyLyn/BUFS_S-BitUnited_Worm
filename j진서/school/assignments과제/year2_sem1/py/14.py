with open("a1.txt", "r") as file:
    numbers = [int(line.strip()) for line in file if line.strip()]

total = sum(numbers)
max = max(numbers)
min = min(numbers)
avg = total / len(numbers)

print(f"총합: {total}")
print(f"최대값: {max}")
print(f"최소값: {min}")
print(f"평균: {avg}")
