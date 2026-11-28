ASM = nasm
ASMFLAGS = -f elf64
LD = ld
TARGET = tarefa3
SOURCE = tarefa3-Grupo14.asm
OBJECT = tarefa3.o

.PHONY: all run clean

all: $(TARGET)

$(TARGET): $(OBJECT)
	$(LD) $(OBJECT) -o $(TARGET)

$(OBJECT): $(SOURCE)
	$(ASM) $(ASMFLAGS) $(SOURCE) -o $(OBJECT)

run: $(TARGET)
	./$(TARGET)


clean:
	rm -f $(OBJECT) $(TARGET)