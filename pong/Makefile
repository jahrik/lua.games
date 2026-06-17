GAME := pong
LOVE := $(HOME)/love.AppImage

.PHONY: build run test clean

build: $(GAME).love

$(GAME).love: conf.lua main.lua $(wildcard src/*.lua)
	zip -9 -r $@ conf.lua main.lua src/

run: build
	$(LOVE) $(GAME).love

test:
	luajit spec/runner.lua

coverage:
	luajit spec/coverage.lua

clean:
	rm -f $(GAME).love $(GAME)

# Fuse the .love into a standalone executable alongside the AppImage.
# The result runs on any Linux without a separate LÖVE install.
dist: build
	cp $(LOVE) $(GAME)
	zip -A $(GAME)
	chmod +x $(GAME)
