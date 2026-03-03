# 리스트에서 in 연산자의 활용
numbers = [1, 3, 5, 7, 9]
result = 3 in numbers
print(result) # True
'''
3 in numbers는 숫자 3이 리스트 numbers안에 존재하는지를 확인하고, 위 예시의 경우, 존재하므로 True를 반환합니다.
'''

# 반복문에서 in 연산자의 활용
fruits = ["apple", "banana", "cherry"]
for fruit in fruits:
    print(fruit)
'''
위의 for문에서 in은 fruits 리스트 안의 요소들을 하나씩 꺼내며 반복합니다. 
첫 예시와는 달리 포함 여부 확인이 아닌, 반복에 사용되게 됩니다.
'''

# 문자열 포함 여부
prompt = "Hello, my name is Jin!"
result = "Jin" in prompt
print(result) # True
'''
이 예제에서의 in연산자는 첫 예시와 비슷하게, 문자열 안에서 특정 문자열인 Jin을 확인하여 True/False값을 반환하게 됩니다.
'''
