BLANG ?= blang
CC = clang
OBJCOPY ?= objcopy
PKG_CONFIG ?= pkg-config
BFLAGS ?= -O2
SDL_LIBS = $(shell $(PKG_CONFIG) --libs sdl2)

.PHONY: all run test clean check
all: build/raid

check:
	@case "$$(uname -s):$$(uname -m)" in Linux:x86_64) ;; *) echo 'needs 64 bit x86 linux for now'; exit 1;; esac
	@command -v "$(BLANG)" >/dev/null || { echo 'install blang or set BLANG=/path/to/blang'; exit 1; }
	@command -v "$(OBJCOPY)" >/dev/null || { echo 'need objcopy (binutils)'; exit 1; }
	@$(PKG_CONFIG) --exists 'sdl2 >= 2.0.5' || { echo 'need sdl2 >= 2.0.5'; exit 1; }

build:
	mkdir -p $@

build/game.o: src/game.b | build check
	$(BLANG) $(BFLAGS) -c $< -o $@

build/cabinet.o: src/cabinet.b imports.txt | build check
	$(BLANG) $(BFLAGS) -c $< -o build/cabinet.raw.o
	$(OBJCOPY) --redefine-syms=imports.txt build/cabinet.raw.o $@
	rm -f build/cabinet.raw.o

# clang is only the linker here, no c compilation.
build/raid: build/game.o build/cabinet.o
	$(CC) -no-pie $(LDFLAGS) $^ $(SDL_LIBS) -o $@

run: all
	./build/raid

test: all
	SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy RAID_TEST_FRAMES=120 ./build/raid
	SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy RAID_TEST_FRAMES=4200 RAID_TEST_PLAY=1 ./build/raid

clean:
	rm -rf build
