# chip8

A CHIP-8 emulator written in [Zig](https://ziglang.org/), using SDL2 for video and input.

It runs the original CHIP-8 instruction set on a 64×32 monochrome display, scaled up to a 1024×512 window.

## Features

- Full CHIP-8 CPU core (`src/cpu.zig`): 4 KB memory, 16 registers `V0`–`VF`, index register, 16-level call stack (32 entries), delay and sound timers, and the built-in hex font set
- 64×32 display rendered through an SDL2 streaming texture
- 16-key hex keypad mapped onto the left side of a QWERTY keyboard
- Loads any `.ch8` ROM from the command line
- A large collection of test ROMs in `test-roms/` (games, demos, programs and hires variants)

## Requirements

- [Zig](https://ziglang.org/download/) (the build uses the `std.Build` API with `root_source_file`, so use a release from the 0.12/0.13 era)
- SDL2 headers and library. The repo bundles SDL2 headers in `SDL2/include` and a prebuilt SDL2 in `SDL2/lib`, which `build.zig` links against, so a system install isn't required for the default build

## Build and run

```sh
git clone https://github.com/86hrs/chip8.git
cd chip8

# build
zig build

# run a ROM
zig build run -- "test-roms/programs/IBM Logo.ch8"
```

You can also run the built binary directly:

```sh
./zig-out/bin/chip8 path/to/rom.ch8
```

If no ROM path is given, the emulator prints a message and exits.

## Controls

The CHIP-8 hex keypad is mapped like this:

```
CHIP-8 keypad        Keyboard
┌───┬───┬───┬───┐    ┌───┬───┬───┬───┐
│ 1 │ 2 │ 3 │ C │    │ 1 │ 2 │ 3 │ 4 │
├───┼───┼───┼───┤    ├───┼───┼───┼───┤
│ 4 │ 5 │ 6 │ D │    │ Q │ W │ E │ R │
├───┼───┼───┼───┤    ├───┼───┼───┼───┤
│ 7 │ 8 │ 9 │ E │    │ A │ S │ D │ F │
├───┼───┼───┼───┤    ├───┼───┼───┼───┤
│ A │ 0 │ B │ F │    │ Z │ X │ C │ V │
└───┴───┴───┴───┘    └───┴───┴───┴───┘
```

Press `Esc` or close the window to quit.

## Project layout

```
src/
  main.zig   SDL setup, ROM loading, input handling, render loop
  cpu.zig    CHIP-8 CPU: memory, registers, opcode decoding, timers
  root.zig   library stub from the Zig project template
SDL2/        bundled SDL2 headers and prebuilt library
test-roms/   ROM pack (games, demos, programs, hires)
Cowgod's Chip-8 Technical Reference.html   instruction set reference
```

## Status and known limitations

- **No sound.** The sound timer counts down, but no tone is played (there is a `TODO` in `cpu.zig`).
- **No speed control.** The emulator runs one CPU cycle per frame with no sleep (`slow_factor` in `main.zig` is `0`), so speed depends on your machine and may be too fast for some ROMs.
- **Bundled SDL2 is a Linux build.** On macOS or Windows, edit the include and library paths in `build.zig` to point at your own SDL2 install.
- **Original CHIP-8 only.** The SuperChip and MegaChip ROMs under `test-roms/hires` are not supported.

## References

- [Cowgod's Chip-8 Technical Reference](http://devernay.free.fr/hacks/chip8/C8TECH10.HTM) (a copy is included in the repo)
- ROM pack by Revival Studios, in `test-roms/`

## License

No license file is included yet. Note that the ROMs in `test-roms/` belong to their respective authors.
