BIN         := sn8f5703_fw
BUILD_DIR   := ./build
SRC_DIRS    := ./src ./sn8f5703_chip ./sn8f5703_lib
MAKEFLAGS 	+= --no-print-directory

-include chipcfg.mfg

# PROG SETTINGS

FLASH_SIZE  	?= 	8192
IRAM_SIZE   	?= 	256
XRAM_SIZE   	?= 	256
XRAM_LOC    	?= 	0
PORT        	?= 	COM4

# FREQ/STACK SETTINGS

FLASH_DIV	    ?=	0x00u
CPU_DIV		    ?=	0x05u
STACK_LOC	    ?=	128
CFLAGS			+=	-DCKON_DIV=$(FLASH_DIV) -DFCPU_DIV=$(CPU_DIV) -DSTCK_LOC=$(STACK_LOC)

# CHIP SETTINGS

WATCHCLK	   	?= 	0xC0
RESETPIN	   	?= 	0x30
NOISEFILT   	?= 	0x01
WATCHDOG   		?= 	0xA0
CLOCKSRC   		?= 	0x0E
SECURITY   		?= 	0x01
CFLAGS			+=	-DWATCHCLK_SET=$(WATCHCLK) \
					-DRESETPIN_SET=$(RESETPIN) \
					-DNOISEFILT_SET=$(NOISEFILT) \
					-DWATCHDOG_SET=$(WATCHDOG) \
					-DCLOCKSRC_SET=$(CLOCKSRC) \
					-DSECURITY_SET=$(SECURITY)

#Default (0x00B4)
CODE_LOC	:= 0x00B4

CC          := sdcc
AS          := sdas8051
MAKEBIN     := makebin
FLASH       := sn8flash
AWK         := $(or $(shell command -v awk 2>/dev/null),$(shell command -v busybox 2>/dev/null) awk)

C_SRCS      := $(shell find $(SRC_DIRS) -type f -name "*.c" 2>/dev/null)
ASM_SRCS    := $(shell find $(SRC_DIRS) -type f -name "*.asm" 2>/dev/null)

C_OBJS      := $(patsubst %.c,$(BUILD_DIR)/%.c.rel,$(C_SRCS))
ASM_OBJS    := $(patsubst %.asm,$(BUILD_DIR)/%.asm.rel,$(ASM_SRCS))
OBJS        := $(C_OBJS) $(ASM_OBJS)
DEPS        := $(C_OBJS:.rel=.d)

# Listing outputs: generated assembly (compiler output) per C file
C_GENASM    := $(patsubst %.c,$(BUILD_DIR)/%.c.gen.asm,$(C_SRCS))

INC_DIRS    := $(SRC_DIRS)
INC_FLAGS   := $(addprefix -I,$(INC_DIRS))
# Common compile flags (no -c / -S here so they can be reused)
CFLAGS_BASE := $(INC_FLAGS) -mmcs51 --model-small --opt-code-size --no-xinit-opt --std-sdcc11 --Werror

# Compile-only flags for C translation units
# --fverbose-asm adds C source comments to the generated assembly
CFLAGS      += $(CFLAGS_BASE) --fverbose-asm -MMD
ASFLAGS     := -los $(INC_FLAGS)

# Linker / target flags passed when producing the Intel HEX image
LDFLAGS     := -mmcs51 --model-small --opt-code-size \
               --code-size $(FLASH_SIZE) \
               --xram-size $(XRAM_SIZE) --xram-loc $(XRAM_LOC) \
               --iram-size $(IRAM_SIZE) \
               --out-fmt-ihx \
			   --code-loc $(CODE_LOC) \
			   -Wl-bBOOTCONF=0x94 \
			   -Wl-bCONFSEG=0x1FF6

.PHONY: help all clean flashdtr flash size listing clreb clrebf clrebfdtr

help:
	@echo
	@echo "SN8F5703-SDCC V1.0"
	@echo
	@echo " Options:"
	@echo
	@echo "  build		-	Build Intel HEX Image"
	@echo "  size		-	Show Build Size | IROM, IRAM, XRAM"
	@echo "  flash		-	SN8Flash Default"
	@echo "  flashdtr	-	SN8Flash DTR reset"
	@echo "  clean		-	Deletes Build folder"
	@echo "  clreb		-	Clean & Rebuild"
	@echo "  clrebf	-	Clean & Rebuild | SN8Flash Default"
	@echo "  clrebfdtr	-	Clean & Rebuild | SN8Flash DTR reset"
	@echo 
	@echo " Make Override Vars:"
	@echo 
	@echo "  FLASH_SIZE  	-   	IROM Size, check documentation. (DO NOT CHANGE AS OF NOW)"
	@echo "  IRAM_SIZE  	-   	IRAM Size, check documentation. (DO NOT CHANGE AS OF NOW)"
	@echo "  XRAM_SIZE  	-   	XRAM Size, check documentation. (DO NOT CHANGE AS OF NOW)"
	@echo "  PORT  	-   	COM PORT (DEFAULT: COM4);"
	@echo "		    	* Change this before flashing, otherwise if its COM4, leave it as is..."
	@echo "		    	* You could also modify the Makefile, find PORT and change the COM4 to something else."
	@echo "  FLASH_DIV	- 	Flash Divider Setting, check documentation. (DEFAULT = 0x00u)"
	@echo "  CPU_DIV	- 	fCPU Divider Setting, check documentation. (DEFAULT = 0x05u)"
	@echo "  STACK_LOC	- 	Stack Location Setting. (DEFAULT = 128)"
	@echo
	@echo "  Sample Usage: make flash PORT=COM7"
build: $(BUILD_DIR)/$(BIN).hex $(BUILD_DIR)/$(BIN).bin size

$(BUILD_DIR)/$(BIN).hex: $(OBJS) Makefile
	@mkdir -p $(dir $@)
	@$(CC) $(LDFLAGS) $(EXTRA_LDFLAGS) $(OBJS) -o $@

# Produce a padded 8192-byte raw image only when explicitly requested
$(BUILD_DIR)/$(BIN).bin: $(BUILD_DIR)/$(BIN).hex
	@$(MAKEBIN) -s 8192 $< $@

$(BUILD_DIR)/%.c.rel: %.c Makefile
	@mkdir -p $(dir $@)
	@$(CC) $(CFLAGS) $(EXTRA_FLAGS) -c $< -o $@
	@# sdcc leaves .asm/.lst/.rst/.sym next to the .rel; copy the .lst and
	@# .asm to clearly named files so they are easy to find
	@if [ -f "$(BUILD_DIR)/$*.c.lst" ]; then cp "$(BUILD_DIR)/$*.c.lst" "$(BUILD_DIR)/$*.lst"; fi
	@if [ -f "$(BUILD_DIR)/$*.c.asm" ]; then cp "$(BUILD_DIR)/$*.c.asm" "$(BUILD_DIR)/$*.s.asm"; fi

$(BUILD_DIR)/%.asm.rel: %.asm Makefile
	@mkdir -p $(dir $@)
	@$(AS) $(ASFLAGS) -o $@ $<

# Standalone compiler assembly output (-S), independent of the normal build.
# Usage: make listing    -> build/src/<file>.c.gen.asm for every C file
$(BUILD_DIR)/%.c.gen.asm: %.c Makefile
	@mkdir -p $(dir $@)
	@$(CC) $(CFLAGS_BASE) --fverbose-asm $(EXTRA_FLAGS) -S $< -o $@

listing: $(C_GENASM)
	@echo "Assembly listings written under $(BUILD_DIR)/"
	@echo "Assembler listings (.lst/.rst) are next to each .c.rel after 'make'."

size: $(BUILD_DIR)/$(BIN).hex
	@echo "------------------"
	@if [ -f "$(BUILD_DIR)/$(BIN).mem" ]; then \
		$(AWK) '$$1 == "ROM/EPROM/FLASH" { printf "FLASH: %s / %s bytes\n", $$4, "$(FLASH_SIZE)" }' $(BUILD_DIR)/$(BIN).mem; \
		$(AWK) '/largest spare internal RAM/ { for (i = 1; i <= NF; i++) if ($$i == "with") spare = $$(i+1); printf "IRAM:  %d / %d bytes\n", $(IRAM_SIZE) - spare, $(IRAM_SIZE) }' $(BUILD_DIR)/$(BIN).mem; \
		$(AWK) '$$1 == "EXTERNAL" && $$2 == "RAM" { printf "XRAM:  %s / %s bytes\n", ($$5 == "" ? 0 : $$5), "$(XRAM_SIZE)" }' $(BUILD_DIR)/$(BIN).mem; \
	fi
	@echo "------------------"

flashdtr: build
ifndef PORT
	$(error Variable PORT is not provided. Please use "make flash PORT=COMx")
endif
	$(FLASH) --port $(PORT) -r dtr --connect-delay 1500 write --file $(BUILD_DIR)/$(BIN).hex

flash: build
ifndef PORT
	$(error Variable PORT is not provided. Please use "make flash PORT=COMx")
endif
	$(FLASH) --port $(PORT) --connect-delay 1500 write --file $(BUILD_DIR)/$(BIN).hex

clean:
	@rm -rf $(BUILD_DIR)

clreb:
	@$(MAKE) clean && $(MAKE) build

clrebfdtr:
	@$(MAKE) clean && $(MAKE) flashdtr

clrebf:
	@$(MAKE) clean && $(MAKE) flash

-include $(DEPS)