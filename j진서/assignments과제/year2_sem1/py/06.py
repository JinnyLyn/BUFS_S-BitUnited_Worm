while True:
    user_input = input('숫자 입력: ')
    try:
        input_num = int(user_input)
        break
    except ValueError:
        print("[!] 숫자만 입력해주세요 [!]\n")
        
if input_num % 2 == 0:
    print(f'{input_num}의 홀수 판단: False')
else:
    print(f'{input_num}의 홀수 판단: True')
