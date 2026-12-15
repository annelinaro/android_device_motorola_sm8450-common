LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),hiphi)
include $(CLEAR_VARS)
LOCAL_MODULE := vendor.qti.qspmhal@1.0.vendor
LOCAL_MODULE_CLASS := SHARED_LIBRARIES
LOCAL_MODULE_STEM := vendor.qti.qspmhal@1.0
LOCAL_MODULE_SUFFIX := .so
LOCAL_MULTILIB := 64
LOCAL_VENDOR_MODULE := true
LOCAL_PREBUILT_MODULE_FILE := vendor/motorola/sm8475-common/proprietary/vendor/lib64/vendor.qti.qspmhal@1.0.so
LOCAL_SHARED_LIBRARIES := libhidlbase liblog libutils libcutils libc++
LOCAL_STRIP_MODULE := false
include $(BUILD_PREBUILT)
endif
