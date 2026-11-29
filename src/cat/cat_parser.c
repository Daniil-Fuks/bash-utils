#include <getopt.h>
#include <stdio.h>
#include <string.h>

#include "cat.h"

int get_args(int argc, char** argv, CatFlags* flags) {
  static const struct option long_options[] = {
      {"number-nonblank", no_argument, NULL, 'b'},
      {"number", no_argument, NULL, 'n'},
      {"squeeze-blank", no_argument, NULL, 's'},
      {NULL, 0, NULL, 0}};
  int result = 0;
  int option = 0;
  while ((option = getopt_long(argc, argv, "benstvET", long_options, NULL)) !=
         -1) {
    switch (option) {
      case 'b':
        flags->flag_b = 1;
        break;
      case 'e':
        flags->flag_e = 1;
        flags->flag_v = 1;
        break;
      case 'n':
        flags->flag_n = 1;
        break;
      case 's':
        flags->flag_s = 1;
        break;
      case 't':
        flags->flag_t = 1;
        flags->flag_v = 1;
        break;
      case 'v':
        flags->flag_v = 1;
        break;
      case 'E':
        flags->flag_e = 1;
        break;
      case 'T':
        flags->flag_t = 1;
        break;
      case '?':
        result = 1;
    }
  }
  return result;
}
