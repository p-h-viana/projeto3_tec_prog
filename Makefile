TARGET = tarefa3
SOURCE = tarefa3-Grupo14.asm
OBJECT = tarefa3.o

.PHONY: all run clean

all: $(TARGET)

$(TARGET): $(OBJECT)



$(OBJECT): $(SOURCE)



run: $(TARGET)
	./$(TARGET)


clean:
	rm -f $(OBJECT) $(TARGET)