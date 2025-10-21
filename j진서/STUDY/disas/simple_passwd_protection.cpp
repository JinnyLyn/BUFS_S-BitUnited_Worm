#include <iostream>
using namespace std;

int main() {
  const string legal_psw = "my.good.password";
  string user_psw;

  cout << "Crackme 00h\nenter passwd:"; cin >> user_psw;
  if (user_psw != legal_psw)
    cout << "Wrong password\n";
  else
    cout << ("password ok\nhello, legal user!\n");

  return 0;
}
