#include <iostream>
#include <cstring>
using namespace std;
#define legal_psw "my.good.password"

int main() {
  char user_psw[666];

  cout << "Crackme 00h\nenter passwd:"; cin >> user_psw;
  if (strcmp(legal_psw, user_psw))
    cout << "Wrong password\n";
  else
    cout << ("password ok\nhello, legal user!\n");

  return 0;
}
