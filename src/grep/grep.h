#include <stdio.h>

typedef struct {
  int flag_e;
  int flag_i;
  int flag_v;
  int flag_c;
  int flag_l;
  int flag_n;
} GrepFlags;

int arg_parse(int argc, char** argv, GrepFlags* flags, char*** patterns,
              int* patterns_count);
int file_handler(FILE* file, const GrepFlags* flags, char** patterns,
                 int* patterns_count, char* file_name, int print_file_name);
