import random

'''
random.randrange(start, stop[, step]) #step 파트는 선택.
start 이상 stop 미만의 정수 중 step 간격으로 임의의 값을 반환한다.
stop값만 받으면 0부터 stop미만의 값을 반환한다.
'''
# 예시
num = random.randrange(1, 10)
print(f"random.randrange(1, 10): {num}")


'''
random.randint(a, b)
a 이상 b 이하의 정수 중에서 임의의 값을 반환한다.
범위에 b가 포함된다.
'''
# 예시
num = random.randint(1, 10)
print(f"random.randint: {num}")



'''
random.choice(sequence)
리스트, 튜플, 문자열 등 시퀀스 자료형에서 임의의 요소 하나를 반환합니다.
'''
# 예시
fruits = ['apple', 'banana', 'cherry']
fruit = random.choice(fruits)
print(f"random.choice: {fruits}")
