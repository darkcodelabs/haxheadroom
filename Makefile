# HaxHeadroom — pdc wrapper.

PDC := /home/hakcer/PlaydateSDK/bin/pdc
PDX := build/haxheadroom.pdx
SRC_DIR := source

.PHONY: all clean run

all: $(PDX)

$(PDX): $(shell find $(SRC_DIR) -type f) | build
	@rm -rf $(PDX)
	$(PDC) $(SRC_DIR) $(PDX)

build:
	@mkdir -p build

clean:
	rm -rf build

run: $(PDX)
	@open -a "Playdate Simulator" $(PDX) 2>/dev/null || \
		echo "Open $(PDX) in the Playdate Simulator."
