import random as r

# 처음 작성한 코드
def game():
    get_random = r.randint(0, 2)
    player_selection = int(input("컴퓨터와 가위바위보 대결을 합니다. 선택을 숫자로 해주세요(가위:0, 바위:1, 보:2): "))
    hand = ["가위", "바위", "보"]
    
    pc_selection = hand[int(get_random)]
    player_selection = hand[player_selection]

    print(f'\n당신은 {player_selection}를 선택했습니다.')
    print(f'컴퓨터는 {pc_selection}를 선택했습니다.\n')

    if player_selection == "가위" and pc_selection == "바위":
        print("컴퓨터가 이겼습니다")
    elif player_selection == "가위" and pc_selection == "보":
        print("당신이 이겼습니다")
    elif player_selection == "바위" and pc_selection == "가위":
        print("당신이 이겼습니다")
    elif player_selection == "바위" and pc_selection == "보":
        print("컴퓨터가 이겼습니다")
    elif player_selection == "보" and pc_selection == "가위":
        print("컴퓨터가 이겼습니다")
    elif player_selection == "보" and pc_selection == "바위":
        print("당신이 이겼습니다")
    else:
        print("비겼습니다")

# 더 나은 코드
def game_better():
    hands = ["가위", "바위", "보"]
    outcomes = ["비겼습니다", "당신이 이겼습니다", "컴퓨터가 이겼습니다"]

    while True:
        user_input = input("컴퓨터와 가위바위보 대결을 합니다. 선택을 숫자로 해주세요 (가위:0, 바위:1, 보:2): ")
        try:
            user_input = int(user_input)
            if 0 <= user_input <= 2:
                break
            print("[!] 잘못 입력하셨습니다. 0, 1, 2 중 하나를 선택해주세요 [!]")
        except ValueError:
            print("[!] 잘못 입력하셨습니다. 0, 1, 2 중 하나를 선택해주세요 [!]")

    player = int(user_input)
    computer = r.randint(0, 2)

    print(f"\n당신은 {hands[player]}를 선택했습니다.")
    print(f"컴퓨터는 {hands[computer]}를 선택했습니다.\n")

    result = (player - computer) % 3
    print(outcomes[result])

if __name__ == "__main__":
    try:
        #game()
        game_better()
    except KeyboardInterrupt:
        print("\n\n\n[!] Ctrl+C detected [!]\nGoodbye!")
