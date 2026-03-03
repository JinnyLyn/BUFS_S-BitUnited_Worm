students = ["cheolsu", "younghee", "ayoung"]
korean   = [100, 100, 97]
english  = [90, 100, 80]
avg      = [0, 0, 0]
sum      = [0, 0, 0]

for i in range(len(students)):
    sum[i] = korean[i] + english[i]
    avg[i] = sum[i] / 2

print("="*50)
print("{:<10}{:>5}{:>5}{:>7}{:>8}".format("이름", "국어", "영어", "총합", "평균"))
print("="*50)

for i in range(len(students)):
    print("{:<10}{:>5}{:>5}{:>7}{:>8.2f}".format(students[i], korean[i], english[i], sum[i], avg[i]))

