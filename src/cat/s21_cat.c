#include <getopt.h>
#include <stdio.h>

#include "cat.h"

static int process_path(const char* path, const CatFlags* flags,
                        CatState* state) {
  FILE* file = fopen(path, "r");
  int result = 1;
  if (file == NULL) {
    perror(path);
  } else {
    result = file_processing(file, flags, path, state);
    if (fclose(file) != 0) {
      perror(path);
      result = 1;
    }
  }
  return result;
}

int main(int argc, char* argv[]) {
  CatFlags flags = {0};
  CatState state = {.next_number = 1, .at_line_start = 1};
  int result = get_args(argc, argv, &flags);
  if (result == 0) {
    if (optind == argc) {
      result = file_processing(stdin, &flags, "stdin", &state);
    }
    for (int i = optind; i < argc; i++) {
      if (process_path(argv[i], &flags, &state)) {
        result = 1;
      }
    }
  }
  return result;
}
