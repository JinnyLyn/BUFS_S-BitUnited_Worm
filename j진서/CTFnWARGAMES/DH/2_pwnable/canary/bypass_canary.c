#include <stdio.h>

int main() {
  char memo[8];
  char name[8];

  printf("name: ");
  scanf("%s", name);
  printf("hello %s\n", name);

  printf("memo : ");
  scanf("%s", memo);
  printf("memo %s\n", memo);
  return 0;
}
