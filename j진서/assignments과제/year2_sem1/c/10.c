#include <stdio.h>
#include <string.h>
#include <time.h>
#include <stdlib.h>

const char *hands[3] = {"가위", "바위", "보"};
const char *outcomes[3] = {"비겼습니다", "당신이 이겼습니다", "컴퓨터가 이겼습니다"};

int game(int pc, int player) {
  int result = (player - pc + 3) % 3;
  printf("\n당신은 %s를 선택했습니다.\n", hands[player]);
  printf("컴퓨터는 %s를 선택했습니다.\n", hands[pc]);
  return result;
}

int main() {
  srand(time(NULL));
  int pc_selection = rand() % 3;
  int player_selection = 0;
  char input[10];

  while(1) {
    printf("컴퓨터와 가위바위보 대결을 합니다. 선택을 숫자로 해주세요(가위:0, 바위:1, 보:2): ");
    fgets(input, sizeof(input), stdin);
  
    input[strcspn(input, "\n")] = '\0';

    if (sscanf(input, "%d", &player_selection) == 1 && player_selection >= 0 && player_selection <= 2) {
      break;
    } else {
      printf("[!] 잘못된 입력입니다. 0, 1, 2 중 한가지만 입력해주세요 [!]\n");
    }
  }// 컴퓨터와 사용자의 입력 완료
  
  int result = game(pc_selection, player_selection);
  printf("\n");
  printf("%s\n", outcomes[result]);

  return 0;
}
