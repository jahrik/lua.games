# AGENTS.md

This file provides guidance to AI agents when working with code in this repository.

## Overview

A collection of LÖVE2D (Love2D 11.5) games written in Lua. Each game lives in its own subdirectory with its own `conf.lua` and `main.lua` entry point.

## Running a Game

```bash
love pong/
# or, using the AppImage:
~/love.AppImage pong/
```

## Building & Testing

```bash
cd pong
make build     # create pong.love (distributable, excludes spec/)
make run       # build + launch
make dist      # fuse into standalone Linux binary
make test      # run unit tests (luajit spec/runner.lua)
make coverage  # unit tests + coverage report (luajit spec/coverage.lua)
```

## Architecture

Each game follows the standard LÖVE2D lifecycle:

- `conf.lua` — window config; loaded by LÖVE before `main.lua`
- `main.lua` — wires `love.load`, `love.update(dt)`, `love.draw`, `love.keypressed`; owns the game state machine
- `src/` — one module per entity or system
- `spec/` — unit tests and coverage runner; excluded from `.love` builds

### pong — module map

| File | Role |
|------|------|
| `main.lua` | State machine (`serve` → `playing` → `point` → `gameover`), score tracking, event dispatch |
| `src/config.lua` | All tunable constants (`WIN_SCORE`, `BASE_SPEED`, `MAX_SPEED`, etc.) |
| `src/collision.lua` | Returns a single AABB function `checkCollision(rectA, rectB)` |
| `src/ball.lua` | Ball physics: sub-step movement (tunneling prevention), speed escalation per rally, trail rendering |
| `src/player.lua` | Left paddle; keyboard-controlled (`w`/`s`) |
| `src/ai.lua` | Right paddle; predicts ball landing Y via wall-bounce simulation; per-rally imperfection offset |
| `src/effects.lua` | Particle sparks and screen flash; updated and drawn each frame |
| `src/sounds.lua` | Synthesized PCM beeps (no audio assets); loaded once at startup |

### Conventions

- Entities are global singleton tables (`Ball`, `Player`, `Ai`) using `:` method syntax — no OOP library
- All logic functions accept `sw, sh` (screen width/height) as parameters rather than calling `love.graphics.getWidth/Height()` — keeps them testable without the LÖVE runtime
- `main.lua` passes `sw, sh` down to every `:load`, `:update`, and `:reset` call
- `love.math.random` is used for all in-game randomness so the LÖVE seed controls reproducibility

### Testing

Tests run under plain `luajit` (no busted, no LuaRocks). The harness in `spec/helpers.lua` provides:

- A full `love` mock (graphics, keyboard, sound, audio, math)
- `describe` / `it` / `assert` API matching busted's surface
- `pressKey` / `releaseKey` / `releaseAll` keyboard helpers

Coverage is measured with a custom `debug.sethook` line tracker in `spec/coverage.lua`. Lines matching structural keywords (`end`, `else`, `local function`, etc.) are excluded because LuaJIT does not fire line events for them.

Current state: **67 tests, 100% line coverage** across all `src/` modules.

## LSP / Editor Config

`.luarc.json` configures lua-language-server for LuaJIT + LÖVE2D (`love2d` third-party library stubs). Load this from your editor root for autocomplete on `love.*` APIs.
