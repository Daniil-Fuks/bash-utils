#ifndef CAT_H
#define CAT_H
#include <stdio.h>

typedef struct {
  int flag_b;
  int flag_e;
  int flag_n;
  int flag_s;
  int flag_t;
  int flag_v;
} CatFlags;

typedef struct {
  int next_number;
  int at_line_start;
  int consecutive_newlines;
} CatState;

int get_args(int argc, char** argv, CatFlags* flags);
int file_processing(FILE* file, const CatFlags* flags, const char* file_name,
                    CatState* state);

#endif
