#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

#include "grep.h"

// Функция для записи шаблона в динамический массив
int add_pattern(char*** patterns, int* count, char* pattern) {
  int result = 0;
  char** temp = realloc(*patterns, (*count + 1) * sizeof(char*));
  if (temp == NULL) {
    fprintf(stderr, "Error: memory allocation failed\n");
    result = 1;
  } else {
    *patterns = temp;
    (*patterns)[*count] = pattern;
    (*count)++;
  }
  return result;
}

int arg_parse(int argc, char** argv, GrepFlags* flags, char*** patterns,
              int* patterns_count) {
  int opt;
  int result = 0;

  while ((opt = getopt(argc, argv, "e:ivcln")) != -1) {
    switch (opt) {
      case 'e':
        flags->flag_e = 1;
        if (add_pattern(patterns, patterns_count, optarg) != 0) {
          result = 1;
        }
        break;
      case 'i':
        flags->flag_i = 1;
        break;
      case 'v':
        flags->flag_v = 1;
        break;
      case 'c':
        flags->flag_c = 1;
        break;
      case 'l':
        flags->flag_l = 1;
        break;
      case 'n':
        flags->flag_n = 1;
        break;
      case '?':
        result = 1;
        break;
    }
  }
  if (!flags->flag_e && optind < argc) {
    if (add_pattern(patterns, patterns_count, argv[optind]) != 0) {
      result = 1;
    }
    optind++;
  }
  return result;
}
