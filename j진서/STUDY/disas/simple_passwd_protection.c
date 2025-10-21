#include <stdio.h>
#include <string.h>
#define legal_psw "my.good.password"

int main() {
  char user_psw[666];

  printf("Crackme 00h\nenter passwd:");
  scanf("%s", user_psw);
  if (strcmp(legal_psw, user_psw))
    printf("Wrong password\n");
  else
    printf("password ok\nhello, legal user!\n");

  return 0;
}
