#include <stdio.h>

#include "cat.h"

void handle_flag_v(int ch, int* symbol_printed) {
  int high_bit = ch >= 128;
  if (high_bit) {
    putchar('M');
    putchar('-');
    ch &= 127;
  }
  if (ch < 32 && (high_bit || (ch != '\t' && ch != '\n'))) {
    putchar('^');
    putchar(ch + '@');
    *symbol_printed = 1;
  } else if (ch == 127) {
    printf("^?");
    *symbol_printed = 1;
  } else if (high_bit) {
    putchar(ch);
    *symbol_printed = 1;
  }
}

void handle_flag_e(int ch, int* symbol_printed) {
  if (ch == '\n') {
    putchar('$');
    putchar('\n');
    *symbol_printed = 1;
  }
}

int handle_flag_s(int ch, int* consecutive_newlines, int string_is_empty) {
  int result = 1;
  if (ch != '\n') {
    *consecutive_newlines = 0;
  } else if (string_is_empty && *consecutive_newlines > 0) {
    result = 0;
  } else {
    *consecutive_newlines = string_is_empty ? 1 : 0;
  }
  return result;
}

void handle_flag_t(int ch, int* symbol_printed) {
  if (ch == '\t') {
    printf("^I");
    *symbol_printed = 1;
  }
}

void check_flags(const CatFlags* flags, int ch, int* symbol_printed) {
  if (flags->flag_e) {
    handle_flag_e(ch, symbol_printed);
  }
  if (flags->flag_t) {
    handle_flag_t(ch, symbol_printed);
  }
  if (flags->flag_v) {
    handle_flag_v(ch, symbol_printed);
  }
  if (!*symbol_printed) {
    putchar(ch);
  }
}

static void print_character(int ch, const CatFlags* flags, CatState* state) {
  int number_line = flags->flag_b ? ch != '\n' : flags->flag_n;
  if (state->at_line_start && number_line) {
    printf("%6d\t", state->next_number++);
  }
  int symbol_printed = 0;
  check_flags(flags, ch, &symbol_printed);
  state->at_line_start = ch == '\n';
}

int file_processing(FILE* file, const CatFlags* flags, const char* file_name,
                    CatState* state) {
  int ch;
  while ((ch = fgetc(file)) != EOF) {
    if (!flags->flag_s ||
        handle_flag_s(ch, &state->consecutive_newlines, state->at_line_start)) {
      print_character(ch, flags, state);
    }
  }
  int result = ferror(file) != 0;
  if (result) {
    perror(file_name);
  }
  return result;
}
