
CC = gcc
CFLAGS = -Wall -Wextra -Werror -std=c11

TARGET = s21_cat
SOURCES = s21_cat.c cat_parser.c cat_processor.c
HEADERS = cat.h

.PHONY: all clean rebuild

all: $(TARGET)

$(TARGET): $(SOURCES) $(HEADERS)
	$(CC) $(CFLAGS) $(SOURCES) -o $(TARGET)

rebuild: clean
	$(MAKE) all

clean:
	rm -f $(TARGET)
