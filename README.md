# lua.games

A collection of games built with [LÖVE2D](https://love2d.org/) (Love2D 11.5) and Lua.

## Games

### Pong

Neon arcade pong with synthesized audio, particle effects, and a trajectory-predicting AI opponent. First to 7 points wins.

**Controls:** `W` / `S` to move your paddle &nbsp;·&nbsp; `Space` to serve &nbsp;·&nbsp; `Esc` to quit

### Snake

Neon arcade snake with synthesized audio and particle effects. Eat food to grow, speed increases every 5 food. Don't hit the walls or yourself.

**Controls:** `WASD` or `Arrow Keys` to move &nbsp;·&nbsp; `Space` to start &nbsp;·&nbsp; `Esc` to quit

## Requirements

LÖVE2D 11.5. On SteamOS / Arch:

```bash
sudo pacman -S love
```

Or download the AppImage from [love2d.org](https://love2d.org/):

```bash
wget https://github.com/love2d/love/releases/download/11.5/love-11.5-x86_64.AppImage -O ~/love.AppImage
chmod +x ~/love.AppImage
```

## Running

```bash
# From source
love pong/
love snake/

# From a built .love file
~/love.AppImage pong/pong.love
~/love.AppImage snake/snake.love
```

## Building & Distributing

```bash
cd pong   # or cd snake
make build   # → <game>.love  (shareable, requires LÖVE)
make run     # build + launch
make dist    # → <game>  (self-contained Linux binary, ~40 MB, no LÖVE needed)
make clean   # remove build artifacts
```

`make dist` fuses the game into a standalone executable by appending the `.love` to the LÖVE AppImage. The result runs on any x86-64 Linux without installing anything. To add to Steam (Game Mode on Steam Deck), point a non-Steam game entry at the binary.

## Development

```bash
cd pong   # or cd snake
make test      # run unit tests via LuaJIT
make coverage  # unit tests + per-file line coverage report
```

Tests live in `<game>/spec/` and run with plain `luajit` — no external test framework required.
