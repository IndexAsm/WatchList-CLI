# ============================================================
# AVR Platform Configuration
# ============================================================

MCU ?= atmega328p
F_CPU ?= 16000000UL

PROGRAMMER ?= arduino
PORT ?= /dev/ttyUSB0

COMPILER_C := avr-gcc
COMPILER_CPP := avr-g++
COMPILER_ASM := avr-gcc

OBJCOPY := avr-objcopy
AVRDUDE := avrdude

ARDUINO_AVR ?= $(HOME)/.arduino15/packages/arduino/hardware/avr/1.8.8
CORE_DIR := $(ARDUINO_AVR)/cores/arduino
VARIANT_DIR := $(ARDUINO_AVR)/variants/standard

EXE_NAME := firmware.elf
RUNNER :=

# AVR-specific flags
MCU_FLAGS := -mmcu=$(MCU) -DF_CPU=$(F_CPU)

SYSTEM_INCLUDES := -isystem /usr/avr/include

C_FLAGS += $(MCU_FLAGS) -I$(CORE_DIR) -I$(VARIANT_DIR) $(SYSTEM_INCLUDES)
CPP_FLAGS += $(MCU_FLAGS) -I$(CORE_DIR) -I$(VARIANT_DIR) $(SYSTEM_INCLUDES)
ASM_FLAGS += $(MCU_FLAGS) $(C_MODE_FLAGS)


# Locate all types of raw sources within the core directory
RAW_ARDUINO_CORE_C   := $(wildcard $(CORE_DIR)/*.c)
RAW_ARDUINO_CORE_CPP := $(wildcard $(CORE_DIR)/*.cpp)
RAW_ARDUINO_CORE_ASM := $(wildcard $(CORE_DIR)/*.S)

# Normalize paths explicitly via wildcard to ensure filter matches perfectly
CLEAN_ARDUINO_C   := $(filter-out %/wiring_pulse.c, $(RAW_ARDUINO_CORE_C))
CLEAN_ARDUINO_CPP := $(filter-out %/main.cpp, $(RAW_ARDUINO_CORE_CPP))

# Combine the filtered C/C++ targets along with the raw assembly file (.S)
ARDUINO_CORE_SOURCES := $(CLEAN_ARDUINO_C) $(CLEAN_ARDUINO_CPP) $(RAW_ARDUINO_CORE_ASM)

# Append to your global source collection variable
ALL_SOURCES += $(ARDUINO_CORE_SOURCES)

LINK_FLAGS := $(CPP_MODE_FLAGS) $(MCU_FLAGS)

# AVR upload tools
OBJCOPYFLAGS := -j .text -j .data -O ihex
AVRDUDEFLAGS := -p $(MCU) -c $(PROGRAMMER) -P $(PORT) -b 115200

