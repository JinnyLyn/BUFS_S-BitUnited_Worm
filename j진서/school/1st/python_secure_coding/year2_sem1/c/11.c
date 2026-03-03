#include <stdio.h>
#include <string.h>
#include <stdbool.h>
#include <stdlib.h>

#define ERR_INPUT 1
#define EXIT_SUCCESS 0

// For clearing buffer
void clear_input_buffer() {
  int c;
  while((c = getchar()) != '\n' && c != EOF);
}

// For filtering input
bool get_valid_int(const char *prompt, int *out) {
  char *line = NULL;
  size_t len = 0;
  char *endptr;

  while (1) {
    printf("%s", prompt);
    ssize_t read = getline(&line, &len, stdin);
    if (read == -1) {
      printf("[!] Error while reading input [!]");
      free(line);
      return false;
    }

    if (line[read - 1] == '\n') {
      line[read - 1] = '\0';
    } 

    if (line[0] == '\0') {
      printf("[!] Input is empty. Try again [!]\n");
      continue;
    }

    *out = (int)strtol(line, &endptr, 10);
    if (*endptr != '\0') {
      printf("[!] Invalid integer! Please enter digits only [!]\n");
      continue;
    }
    break;
  }

  free(line);
  return true;
}

// Prime Number checking function
bool is_prime(int n) {
  if (n <= 1) return false;
  if (n <= 3) return true;
  if (n % 2 == 0 || n % 3 == 0) return false;
  for (int i = 5; i*i <= n; i += 6) {
    if (n % i == 0 || n % (i + 2) == 0) return false;
  }
  return true;
}

// Adding up the Prime numbers in range [a, b]
int sum_primes(int a, int b) {
  int total = 0;
  for (int i = a; i <= b; i++) {
    if (is_prime(i)) {
      total += i;
    }
  }
  return total;
}

int main() {
  int a, b = 0;
  printf("Adds up every prime numbers between number [a] and [b]\n");
  
  if (!get_valid_int("type number [a]: ", &a)) return ERR_INPUT;
  if (!get_valid_int("type number [b]: ", &b)) return ERR_INPUT;

  if (a > b) {
    int temp = a;
    a = b;
    b = temp;
  }

  int result = sum_primes(a, b);
  printf("\nSum of all the prime numbers from %d to %d is %d.\n", a, b, result);

  return EXIT_SUCCESS;
}
