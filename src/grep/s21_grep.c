#include <getopt.h>
#include <stdio.h>
#include <stdlib.h>

#include "grep.h"

static int process_files(int argc, char** argv, const GrepFlags* flags,
                         char** patterns, int* patterns_count) {
  int result = 1;
  int print_file_name = argc - optind > 1;
  for (int i = optind; i < argc; i++) {
    FILE* file = fopen(argv[i], "r");
    if (file == NULL) {
      perror(argv[i]);
      result = 2;
    } else {
      int status = file_handler(file, flags, patterns, patterns_count, argv[i],
                                print_file_name);
      if (status == 0 && result == 1) {
        result = 0;
      }
      if (fclose(file) != 0) {
        perror(argv[i]);
        result = 2;
      }
    }
  }
  return result;
}

int main(int argc, char** argv) {
  GrepFlags flags = {0};
  int result = 1;
  char** patterns = NULL;
  int patterns_count = 0;
  int parse_error = arg_parse(argc, argv, &flags, &patterns, &patterns_count);
  if (parse_error || patterns_count == 0) {
    result = 2;
  } else {
    result = process_files(argc, argv, &flags, patterns, &patterns_count);
  }
  free(patterns);
  return result;
}
