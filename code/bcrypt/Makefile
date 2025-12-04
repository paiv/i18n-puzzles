CFLAGS=-O2

.PHONY: all
all: bcrypt.so

bcrypt.so: bcrypt.o blowfish.o
	$(CC) $(CFLAGS) $(LDFLAGS) -shared -o $@ $^ $(LDLIBS)

.PHONY: clean
clean:
	rm -f *.o
