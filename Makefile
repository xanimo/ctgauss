CC ?= cc
CFLAGS ?= -O2
CFLAGS += -std=c99 -Wall -Wextra -pedantic -Iinclude
AR ?= ar

all: libctgauss.a

src/ctgauss.o: src/ctgauss.c src/recip_table.h include/ctgauss.h
	$(CC) $(CFLAGS) -c $< -o $@

libctgauss.a: src/ctgauss.o
	$(AR) rcs $@ $^

test/test_ctgauss: test/test_ctgauss.c test/vectors.h libctgauss.a
	$(CC) $(CFLAGS) $< libctgauss.a -o $@

test/harness: test/harness.c libctgauss.a
	$(CC) $(CFLAGS) $< libctgauss.a -o $@

test/harness_ct: test/harness.c src/ctgauss.c src/recip_table.h
	$(CC) $(CFLAGS) -g -DCT_CHECK test/harness.c src/ctgauss.c -o $@

check: test/test_ctgauss
	./test/test_ctgauss

# fails if any branch or address depends on the inputs. needs valgrind.
ctcheck: test/harness_ct
	valgrind -q --error-exitcode=1 ./test/harness_ct < test/ct_inputs.txt > /dev/null

clean:
	rm -f src/*.o libctgauss.a test/test_ctgauss test/harness test/harness_ct

.PHONY: all check ctcheck clean
