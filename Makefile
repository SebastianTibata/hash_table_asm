AS      = nasm
ASFLAGS = -f elf64
LD      = ld
LDFLAGS = -lc -dynamic-linker /lib64/ld-linux-x86-64.so.2

OBJS = node.o linked_list.o hashtable.o main.o

all: hashtable

node.o: node.asm
	$(AS) $(ASFLAGS) node.asm -o node.o

linked_list.o: linked_list.asm
	$(AS) $(ASFLAGS) linked_list.asm -o linked_list.o

hashtable.o: hashtable.asm
	$(AS) $(ASFLAGS) hashtable.asm -o hashtable.o

main.o: main.asm
	$(AS) $(ASFLAGS) main.asm -o main.o

hashtable: $(OBJS)
	$(LD) $(OBJS) -o hashtable $(LDFLAGS) -e main

clean:
	rm -f *.o hashtable
