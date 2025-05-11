'''
insert(index, element)
지정한 위치 index에 element를 삽입합니다. 기존 요소는 뒤로 밀립니다.
'''
# 예시
fruits = ['apple', 'banana', 'cherry']
fruits.insert(1, 'orange')
print(fruits) # ['apple', 'orange', 'banana', 'cherry']



'''
remove(element)
리스트에서 처음 등장하는 요소를 삭제합니다. 값이 없다면 ValueError를 돌려줍니다.
'''
# 예시
numbers = [1, 2, 3, 2, 4]
numbers.remove(2)
print(numbers) # [1, 3, 2, 4]



'''
count(element)
리스트에서 해당 요소가 몇 번 나오는지를 반환합니다.
'''
# 예시
letters = ['a', 'b', 'a', 'c', 'a']
count_a = letters.count('a')
print(f'a의 개수: {count_a}') # a의 개수: 3



'''
sort([reverse=True]) # 내부 옵션은 선택.
리스트의 요소를 오름차순으로 정렬합니다. 내림차순 정렬은 reverse=True 옵션 사용.
'''
# 예시
nums = [5, 2, 9, 1]
nums.sort(reverse=True)
print(f'내림차순: {nums}') # 내림차순: [9, 5, 2, 1]



'''
pop([index])
지정한 인덱스의 요소를 제거하고 반환합니다. 인덱스를 생략하면 마지막 요소를 제거하고 반환합니다.
'''
# 예시
stack = [10, 20, 30]
last = stack.pop()
print("꺼낸 값:", last)     # 꺼낸 값: 30
print("남은 리스트:", stack)  # 남은 리스트: [10, 20]

first = stack.pop(0)
print("첫 요소:", first)     # 첫 요소: 10
print("리스트:", stack)      # 리스트: [20]



'''
reverse()
리스트 요소들의 순서를 뒤집습니다 (정렬아님). 원본을 직접 변경함.
'''
# 예시
nums = [1, 2, 3, 4]
nums.reverse()
print(nums)  # [4, 3, 2, 1]
