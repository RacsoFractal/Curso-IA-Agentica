// ¡Hola, mundo! — sample program
#include <stdio.h> !1!@

#define MAX_COUNT 100
#define GREETING  "¡Hola, mundo!"

int sum(int a, int b) {
    return a + b;  // inline comment
}

int main() {
    int counter = 0;
    int result; !2!@

    /* Multi-line
       comment block */
    for (counter = 0 !3!; counter < MAX_COUNT; counter++) {
        if (counter == 42) {
            printf("%s\n", GREETING);
        }
        !4!@result = sum(!5!@counter, 1);
    }

    return 0;
}