# ============================================================
# Common build configuration
# ============================================================

# Build directories and output
BUILD_DIR := build/$(PLATFORM)/$(MODE)
OBJ_DIR := $(BUILD_DIR)/obj
DEP_DIR := $(BUILD_DIR)/dep

# Language and mode settings
CPPVER ?= c++23

ifeq ($(MODE),debug)
	C_MODE_FLAGS := -g -O0
	CPP_MODE_FLAGS := -g -O0
	ASM_MODE_FLAGS :=
else ifeq ($(MODE),release)
	C_MODE_FLAGS := -O3
	CPP_MODE_FLAGS := -O3
	ASM_MODE_FLAGS :=
else
	$(error Unknown MODE: $(MODE))
endif

# Common compiler flags
C_FLAGS := \
	-Wall \
	-Isrc \
	-Isrc/core \
	-Ilibraries \
	-Ilibraries/Math/include

CPP_FLAGS := \
	-Wall \
	-std=$(CPPVER) \
	-Isrc \
	-Isrc/core \
	-Ilibraries \
	-Ilibraries/Math/include

ASM_FLAGS :=

C_FLAGS += $(C_MODE_FLAGS)
CPP_FLAGS += $(CPP_MODE_FLAGS)

# ============================================================
# Dynamic Source Discovery Pipeline
# ============================================================

# 1. Shared core files (always required)
# Dynamically discover all source files under src/core so every core
# translation unit is compiled without manual edits.
CORE_SOURCES     := $(shell find src/core -type f \( -name '*.cpp' -o -name '*.c' -o -name '*.S' \) -print)
LIB_CORE_SOURCES := $(shell find libraries -type f \( -name '*.cpp' -o -name '*.c' -o -name '*.S' \) -path '*/src/core/*' -print)

# 2. Dynamic platform files (automatically scans every C/C++/Assembly file in the directory)
PLATFORM_DIR     := src/platform/$(PLATFORM)
PLATFORM_LIB_DIR := libraries/Math/src/platform/$(PLATFORM)

PLATFORM_SOURCES := $(wildcard $(PLATFORM_DIR)/*.cpp) \
                    $(wildcard $(PLATFORM_DIR)/*.c)   \
                    $(wildcard $(PLATFORM_DIR)/*.S)

PLATFORM_LIB_SOURCES := $(wildcard $(PLATFORM_LIB_DIR)/*.cpp) \
                        $(wildcard $(PLATFORM_LIB_DIR)/*.c)   \
                        $(wildcard $(PLATFORM_LIB_DIR)/*.S)

# 3. Consolidate all local project sources
ALL_SOURCES = $(CORE_SOURCES) $(LIB_CORE_SOURCES) $(PLATFORM_SOURCES) $(PLATFORM_LIB_SOURCES) $(EXTRA_SOURCES)

# Optional: platforms can append additional sources via EXTRA_SOURCES

# ------------------------------------------------------------
# Object File Conversion Pipeline
# Using lazy evaluation (=) to catch appended sources from avr.mk
# ------------------------------------------------------------

# Separate your sources into native relative paths vs absolute framework paths
ABS_SRCS = $(filter /%,$(ALL_SOURCES))
REL_SRCS = $(filter-out /%,$(ALL_SOURCES))

# Process local relative paths normally
OBJECTS = $(patsubst %.cpp,$(OBJ_DIR)/%.o,$(filter %.cpp,$(REL_SRCS))) \
          $(patsubst %.c,$(OBJ_DIR)/%.o,$(filter %.c,$(REL_SRCS))) \
          $(patsubst %.S,$(OBJ_DIR)/%.o,$(filter %.S,$(REL_SRCS))) \
          $(patsubst %.asm,$(OBJ_DIR)/%.o,$(filter %.asm,$(REL_SRCS)))

# Process absolute path files safely by nesting them under $(OBJ_DIR)/abs/
OBJECTS += $(patsubst /%.cpp,$(OBJ_DIR)/abs/%.o,$(filter %.cpp,$(ABS_SRCS))) \
           $(patsubst /%.c,$(OBJ_DIR)/abs/%.o,$(filter %.c,$(ABS_SRCS))) \
           $(patsubst /%.S,$(OBJ_DIR)/abs/%.o,$(filter %.S,$(ABS_SRCS)))

# Establish matching dependency files paths
DEP_FILES = $(patsubst $(OBJ_DIR)/%.o,$(DEP_DIR)/%.d,$(OBJECTS))

# Compiler toolchain
AR := ar rcs
