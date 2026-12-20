ROOT := $(CURDIR)
BUILD_DIR := $(ROOT)/build
SCRIPT_DIR := $(ROOT)/scripts

PRJ_NAME := prj

# Vivado command line arguments
VIVADO := vivado -mode batch -notrace

.PHONY: all project bitstream program clean

all: project bitstream

project:
	mkdir -p $(BUILD_DIR)
	cd $(BUILD_DIR) && $(VIVADO) -source $(SCRIPT_DIR)/create_project.tcl -tclargs --origin_dir $(ROOT) --project_name $(PRJ_NAME)

bitstream:
	cd $(BUILD_DIR) && $(VIVADO) -source $(SCRIPT_DIR)/generate_bitstream.tcl -tclargs --project_name $(PRJ_NAME)

program:
	@if [ ! -d "$(BUILD_DIR)" ]; then \
		echo "ERROR: '$(BUILD_DIR)' does not exist. Run 'make' first to generate the bitstream."; \
		exit 1; \
	fi
	cd $(BUILD_DIR) && $(VIVADO) -source $(SCRIPT_DIR)/program_board.tcl -tclargs --project_name $(PRJ_NAME)

clean:
	rm -rf $(BUILD_DIR)
