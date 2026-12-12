# raid

a little retro arcade space shooter written entirely in [B](https://github.com/sergev/blang), using SDL2 through direct c ffi. inspired by arcade games from the late 70s and early 80s.

has 8 rounds, different enemies, bosses, powerups, sound effects and persistent high scores. all graphics and sounds are generated in code.

## dependencies

- blang
- sdl2
- clang
- make
- pkg-config
- binutils

## building and running

```sh
make
make run
```

currently targets x86_64 linux.

## controls

- wasd / arrows - move
- space / z - shoot
- x / shift - pulse
- enter - start
- p - pause
- m - mute
- f11 - fullscreen
- f10 - quit

## license

mit
