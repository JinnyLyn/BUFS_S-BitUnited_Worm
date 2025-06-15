#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int lame(int value) {
	int array1[8];
	int array2[8];
	array2[0] = array2[1] = array2[2] = array2[3] = value;
	memcpy(&array1, &array2, 8 * sizeof(int));
	return 1;
}

int lame2(int size, int value) {
	int array1[6];
	int array2[6];
	array2[0] = array2[1] = array2[2] = array2[3] = array2[4] = array2[5] = value;
	memcpy(&array1, &array2, size * sizeof(int));
	return 1;
}

void AwesomeSauce() {
	printf("Awwwwwww yeaaahhhhh! All awesome, all the time!\n");
}

int main(int argc, char** argv) {
	int size, value;
	size = strtol(argv[1], "", 10);
	value = strtol(argv[2], "", 16);

	if (!lame(value) || !lame2(size, value)) {
		AwesomeSauce();
	}
	else {
		printf("I am soooo lame :(\n");
	}

	return 0xdeadbeef;
}
