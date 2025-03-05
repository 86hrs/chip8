const std = @import("std");
const print = @import("std").debug.print;
const c = @cImport(@cInclude("SDL2/SDL.h"));
const CPU = @import("cpu.zig");
const process = std.process;

pub fn println(msg: []const u8) void {
    std.debug.print("{s}\n", .{msg});
}

var window: ?*c.SDL_Window = null;
var renderer: ?*c.SDL_Renderer = null;
var texture: ?*c.SDL_Texture = null;

var cpu: *CPU = undefined;

pub fn create_window() void {
    window = c.SDL_CreateWindow("chip8", c.SDL_WINDOWPOS_CENTERED, c.SDL_WINDOWPOS_CENTERED, 1024, 512, 0);
    if (window == null) {
        @panic("SDL Window Creation Failed!");
    }
}
const keymap: [16]c_int = [_]c_int{
    c.SDL_SCANCODE_X,
    c.SDL_SCANCODE_1,
    c.SDL_SCANCODE_2,
    c.SDL_SCANCODE_3,
    c.SDL_SCANCODE_Q,
    c.SDL_SCANCODE_W,
    c.SDL_SCANCODE_E,
    c.SDL_SCANCODE_A,
    c.SDL_SCANCODE_S,
    c.SDL_SCANCODE_D,
    c.SDL_SCANCODE_Z,
    c.SDL_SCANCODE_C,
    c.SDL_SCANCODE_4,
    c.SDL_SCANCODE_R,
    c.SDL_SCANCODE_F,
    c.SDL_SCANCODE_V,
};
pub fn init() void {
    println("CHIP-8z Started!");
    println("Initializing SDL!");

    if (c.SDL_Init(c.SDL_INIT_EVERYTHING) < 0) {
        @panic("SDL Initialization Failed!");
    }

    create_window();
    renderer = c.SDL_CreateRenderer(window, -1, 0);

    if (renderer == null) {
        const err = c.SDL_GetError();
        std.debug.print("{s}\n", .{err});

        @panic("SDL Renderer Initialization Failed!");
    }

    texture = c.SDL_CreateTexture(renderer, c.SDL_PIXELFORMAT_RGBA8888, c.SDL_TEXTUREACCESS_STREAMING, 64, 32);
    if (texture == null) {
        @panic("SDL Texture Creation Failed!");
    }
}

pub fn deinit() void {
    c.SDL_DestroyWindow(window);
    window = null;

    println("Quitting SDL!");
    c.SDL_Quit();
    println("CHIP-8z Exitting!");
}

pub fn loadROM(filename: []const u8, system: *CPU) !void {
    var inputFile = try std.fs.cwd().openFile(filename, .{});
    defer inputFile.close();

    println("Loading ROM!");
    const size = try inputFile.getEndPos();
    print("ROM File Size {}\n", .{size});
    var reader = inputFile.reader();

    for (0..size) |i| {
        system.memory[i + 0x200] = try reader.readByte();
    }

    println("Loading ROM Succeeded!");
}

pub fn buildTexture(system: *CPU) void {
    var bytes: ?[*]u32 = null;
    var pitch: c_int = 0;
    _ = c.SDL_LockTexture(texture, null, @as([*c]?*anyopaque, @ptrCast(&bytes)), &pitch);

    for (0..32) |y| {
        for (0..64) |x| {
            bytes.?[y * 64 + x] = if (system.graphics[y * 64 + x] == 1) 0xFFFFFFFF else 0x000000FF;
        }
    }
    c.SDL_UnlockTexture(texture);
}

pub fn main() !void {
    const slow_factor = 0;
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    var arg_it = try process.argsWithAllocator(allocator);
    _ = arg_it.skip();

    const filename = arg_it.next() orelse {
        println("No ROM file given!\n");
        return;
    };

    init();
    defer deinit();

    cpu = try allocator.create(CPU);
    try cpu.init();

    // Load a ROM
    try loadROM(filename, cpu);

    var keep_open = true;
    while (keep_open) {
        try cpu.cycle();

        var e: c.SDL_Event = undefined;
        while (c.SDL_PollEvent(&e) > 0) {
            switch (e.type) {
                c.SDL_QUIT => keep_open = false,
                c.SDL_KEYDOWN => {
                    if (e.key.keysym.scancode == c.SDL_SCANCODE_ESCAPE) {
                        keep_open = false;
                    }
                    for (0..16) |i| {
                        if (e.key.keysym.scancode == keymap[i]) {
                            cpu.keys[i] = 1;
                        }
                    }
                },
                c.SDL_KEYUP => {
                    for (0..16) |i| {
                        if (e.key.keysym.scancode == keymap[i]) {
                            cpu.keys[i] = 0;
                        }
                    }
                },
                else => {},
            }
        }
        _ = c.SDL_RenderClear(renderer);

        buildTexture(cpu);

        var dest = c.SDL_Rect{ .x = 0, .y = 0, .w = 1024, .h = 512 };
        _ = c.SDL_RenderCopy(renderer, texture, null, &dest);
        _ = c.SDL_RenderPresent(renderer);

        std.time.sleep(12 * 1000 * 1000 * slow_factor);
    }
}
