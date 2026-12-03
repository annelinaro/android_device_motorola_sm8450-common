LOCAL_PATH := $(call my-dir)

ifeq ($(strip $(BOARD_KERNEL_SEPARATED_DTBO)),true)
MKDTIMG := $(HOST_OUT_EXECUTABLES)/mkdtimg$(HOST_EXECUTABLE_SUFFIX)
FDTGET := $(HOST_OUT_EXECUTABLES)/fdtget$(HOST_EXECUTABLE_SUFFIX)
FDTPUT := $(HOST_OUT_EXECUTABLES)/fdtput$(HOST_EXECUTABLE_SUFFIX)
FDTOVERLAY := $(HOST_OUT_EXECUTABLES)/fdtoverlay$(HOST_EXECUTABLE_SUFFIX)
FDTOVERLAYMERGE := $(HOST_OUT_EXECUTABLES)/fdtoverlaymerge$(HOST_EXECUTABLE_SUFFIX)
DTBO_MERGE_DIR := $(TARGET_OUT_INTERMEDIATES)/DTBO_MERGE
DTBO_KERNEL_DTS := $(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ/arch/arm64/boot/dts/vendor/qcom
$(BOARD_PREBUILT_DTBOIMAGE): $(MKDTIMG) $(FDTGET) $(FDTPUT) $(FDTOVERLAY) $(FDTOVERLAYMERGE) $(INSTALLED_KERNEL_TARGET) $(LOCAL_PATH)/merge_dtbs.py
	rm -rf $(DTBO_MERGE_DIR)
	mkdir -p $(DTBO_MERGE_DIR)/base $(DTBO_MERGE_DIR)/techpack $(DTBO_MERGE_DIR)/out $(DTBO_MERGE_DIR)/bin
	printf '#!/bin/sh\nexec fdtoverlay -i "$$1" -o "$$3" "$$2"\n' > $(DTBO_MERGE_DIR)/bin/ufdt_apply_overlay
	chmod +x $(DTBO_MERGE_DIR)/bin/ufdt_apply_overlay
	cp $(DTBO_KERNEL_DTS)/*.dtb $(DTBO_KERNEL_DTS)/*.dtbo $(DTBO_MERGE_DIR)/base/
	for d in $(DTBO_KERNEL_DTS)/*/; do mkdir -p $(DTBO_MERGE_DIR)/techpack/$$(basename $$d) && cp $$d/*.dtbo $(DTBO_MERGE_DIR)/techpack/$$(basename $$d)/ 2>/dev/null || true; done
	PATH=$(DTBO_MERGE_DIR)/bin:$(HOST_OUT_EXECUTABLES):$${PATH} python3 $(LOCAL_PATH)/merge_dtbs.py --base $(DTBO_MERGE_DIR)/base --techpack $(DTBO_MERGE_DIR)/techpack --out $(DTBO_MERGE_DIR)/out
	$(MKDTIMG) create $@ --page_size=$(BOARD_KERNEL_PAGESIZE) $$(find $(DTBO_MERGE_DIR)/out -name '*.dtbo' | sort)
endif
