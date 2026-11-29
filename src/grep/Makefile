CC = gcc
CPPFLAGS += -D_POSIX_C_SOURCE=200809L
CFLAGS = -Wall -Wextra -Werror -std=c11
LDFLAGS =

TARGET = s21_grep
SOURCES = s21_grep.c parse.c grep_handlers.c
HEADERS = grep.h

.PHONY: all clean rebuild

all: $(TARGET)

$(TARGET): $(SOURCES) $(HEADERS)
	$(CC) $(CPPFLAGS) $(CFLAGS) $(SOURCES) $(LDFLAGS) -o $@

rebuild: clean
	$(MAKE) all

clean:
	rm -f $(TARGET)
