#include <regex.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "grep.h"

int print_string(int flag_c, int flag_l, int flag_n, char* line,
                 int line_number, char* file_name, int print_file_name) {
  if (!flag_c && !flag_l) {
    if (print_file_name) {
      printf("%s:", file_name);
    }
    if (flag_n) {
      printf("%d:", line_number);
    }

    printf("%s", line);

    size_t len = strlen(line);
    if (len > 0 && line[len - 1] != '\n') {
      putchar('\n');
    }
  }
  return 1;
}

void print_with_flags(const GrepFlags* flags, char* file_name,
                      int print_file_name, int cnt) {
  if (flags->flag_l && cnt >= 1) {
    printf("%s\n", file_name);
  } else if (flags->flag_c) {
    if (print_file_name) {
      printf("%s:", file_name);
    }
    printf("%d\n", cnt);
  }
}

int regex_handle(char* pattern, char* line, int flag_i) {
  regex_t regex;
  int search_flag = REG_NOSUB;
  int result = REG_NOMATCH;

  if (flag_i) {
    search_flag |= REG_ICASE;
  }

  // компилируем выражение
  if (pattern[0] == '\0') {
    result = 0;
  } else if (regcomp(&regex, pattern, search_flag) == 0) {
    // Находим совпадения
    result = regexec(&regex, line, 0, NULL, 0);
    regfree(&regex);
  }
  return result;
}

int matches_patterns(char* line, char** patterns, int count, int ignore_case) {
  int matched = 0;
  for (int i = 0; i < count && !matched; i++) {
    matched = regex_handle(patterns[i], line, ignore_case) == 0;
  }
  return matched;
}

int file_handler(FILE* file, const GrepFlags* flags, char** patterns,
                 int* patterns_count, char* file_name, int print_file_name) {
  int cnt = 0;
  char* line = NULL;
  int line_number = 0;
  size_t capacity = 0;
  ssize_t length;

  // Проходим по каждой строке.
  while (!(flags->flag_l && cnt > 0) &&
         (length = getline(&line, &capacity, file)) != -1) {
    line_number++;
    if (length > 0 && line[length - 1] == '\n') {
      line[length - 1] = '\0';
    }
    int matched =
        matches_patterns(line, patterns, *patterns_count, flags->flag_i);
    if (length > 0 && line[length - 1] == '\0') {
      line[length - 1] = '\n';
    }
    if (flags->flag_v) {
      matched = !matched;
    }

    if (matched) {
      cnt++;
      print_string(flags->flag_c, flags->flag_l, flags->flag_n, line,
                   line_number, file_name, print_file_name);
    }
  }
  free(line);
  print_with_flags(flags, file_name, print_file_name, cnt);
  return cnt > 0 ? 0 : 1;
}
