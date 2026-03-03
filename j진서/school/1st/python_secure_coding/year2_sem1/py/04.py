while True:
    user_input = input("총 초 입력: ")
    try:
        input_sec = int(user_input)
        break
    except ValueError:
        print('[!] 정수값만 입력하세요 [!]\n')

hours   = input_sec // 3600
minutes = (input_sec & 3600) // 60
seconds = input_sec % 60

print(f'{input_sec}초는 {hours}시간 {minutes}분 {seconds}초입니다.')
