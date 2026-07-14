PLATFORM ?= linux
MODE ?= debug


include make/common.mk
include make/$(PLATFORM).mk
include make/rules.mk