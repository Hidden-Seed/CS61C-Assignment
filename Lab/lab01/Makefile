CC       = gcc
CFLAGS   = -g -Wall -Wextra
WORK_DIR = $(shell pwd)

BINS = eccentric hello interactive_hello segfault_ex no_segfault_ex

$(BINS): %: %.c
	$(CC) $(CFLAGS) -o $@ $^

no_segfault_ex_error: no_segfault_ex.c
	$(CC) $(CFLAGS) -DERROR -fsanitize=address -O0 -o $@ $^

test_ll_cycle: test_ll_cycle.c ll_cycle.c
	$(CC) $(CFLAGS) -o $@ $^

.PHONY: clean
clean:
	rm -f $(BINS)
