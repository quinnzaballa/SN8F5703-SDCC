# SN8F5703 SDCC template

This contains multiple samples for the SN8F570320SG, This should work in the SN8F5703X... Family, regardless of that, this project is to create a reliable github source code for this chip, since Keil uVision 5 needs license for you to access the whole IROM for this specific chip.

SDCC on the otherhand is a free compiler, due to some quirks, I have to manually set the boot of this baby, this is used for my AMT related subjects that requires Avionics related circuits to make the project works, its cheap asf, and works like a Arduino which of course, limited IRAM and XRAM, which are 256 bytes each. thats enough really... I am tired of spending 300PHP+ for a mcu that only does for loops and specific programs that is only 300 lines of code.

SN8F5703 already has all the peripherals you need, but in my specific chip, theres no SPI bonded out, only I2C, which is fine...

## Used software

- SDCC compiler:
  - Windows: [use the official installer](https://sdcc.sourceforge.net/index.php#Download).
  - Linux: install from your package manager, e.g. `apt update && apt install sdcc`
- Make:
  - Windows: download [build tools from xPack](https://github.com/xpack-dev-tools/windows-build-tools-xpack/releases), extract, and add `bin` directory to your `PATH` environment variable.
  - Linux: install from your package manager, e.g. `apt update && apt install make`
- SN8Flash flash tool:
  - Download it from the [official repository](https://github.com/silicagel777/SN8Flash) and add to your `PATH` environment variable
- Visual Studio Code
  - Download it from the [official website](https://code.visualstudio.com/) and install the [C++ extension](https://code.visualstudio.com/docs/languages/cpp). You may also install the [quick-run-panel](https://marketplace.visualstudio.com/items/?itemName=davehart.quick-run-panel) plugin to have easily-accessible buttons for build tasks.

## Usage examples

- Run `make` to build firmware
- Run `make flash PORT=<SERIAL_PORT>` to flash the MCU using SN8Flash
- Run `make clean` to clean build directory
- Run `make help` or `make` to show make options

This project comes with sample VS Code settings in `.vscode` directory, review them and adapt to your liking.

> Layout is retained from Silical Gel, the goat really.
