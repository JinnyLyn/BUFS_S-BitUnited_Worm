#include <stdbool.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <stdio.h>

/*TODO: strcspn, strtol 활용해서 인풋 필터링 할 것.
* 예외문 활용할것. */

bool is_prime(int n) {
  if (n <= 1) return false;
  if (n <= 3) return true;
  if (n % 2 == 0 || n % 3 ==0) return false;

  for(int i = 5; i*i <= n; i += 6) {
    if (n % i == 0 || n % (i+2) == 0) return false;
  }
  return true;
}

int sum_prime(int a, int b) {
  int total = 0;
  for(int i = a; i < b; i++) {
    if (is_prime(i)) {
      total += i;
    }
  }
  return total;
}

int main() {
  int start;
  int end;
  printf("a부터 b까지의 모든 소수의 합을 구합니다.\n");
  printf("a의 값을 입력하세요: ");
  scanf("%d", &start);
  printf("b의 값을 입력하세요: ");
  scanf("%d", &end);

  int result = sum_prime(start, end);
  printf("\n%d부터 %d까지의 모든 소수의 합은 %d 입니다.\n", start, end, result);

  return 0;
}
