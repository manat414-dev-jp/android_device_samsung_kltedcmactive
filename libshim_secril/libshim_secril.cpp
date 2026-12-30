//
// Copyright (C) 2022-2026 The LineageOS Project
// SPDX-License-Identifier: Apache-2.0
//

#include <dlfcn.h>
#include <pthread.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

static size_t strlen8to16_internal(const char* utf8Str, size_t len) {
    size_t utf16Len = 0;
    const char* end = utf8Str + len;
    while (utf8Str < end) {
        unsigned char c = static_cast<unsigned char>(*utf8Str);
        if ((c & 0x80) == 0) {
            utf8Str += 1;
            utf16Len += 1;
        } else if ((c & 0xE0) == 0xC0) {
            utf8Str += 2;
            utf16Len += 1;
        } else if ((c & 0xF0) == 0xE0) {
            utf8Str += 3;
            utf16Len += 1;
        } else if ((c & 0xF8) == 0xF0) {
            utf8Str += 4;
            utf16Len += 2;
        } else {
            utf8Str += 1;
            utf16Len += 1;
        }
    }
    return utf16Len;
}

extern "C" char16_t* strdup8to16(const char* s, size_t* out_len) {
    if (s == nullptr) {
        if (out_len != nullptr) {
            *out_len = 0;
        }
        return nullptr;
    }

    size_t len = strlen(s);
    size_t u16len = strlen8to16_internal(s, len);
    char16_t* ret = static_cast<char16_t*>(malloc((u16len + 1) * sizeof(char16_t)));
    if (ret == nullptr) {
        if (out_len != nullptr) {
            *out_len = 0;
        }
        return nullptr;
    }

    const char* src = s;
    const char* end = s + len;
    char16_t* dst = ret;
    while (src < end) {
        unsigned char c = static_cast<unsigned char>(*src);
        if ((c & 0x80) == 0) {
            *dst++ = static_cast<char16_t>(c);
            src += 1;
        } else if ((c & 0xE0) == 0xC0 && src + 1 < end) {
            uint32_t cp = ((c & 0x1F) << 6) | (static_cast<unsigned char>(src[1]) & 0x3F);
            *dst++ = static_cast<char16_t>(cp);
            src += 2;
        } else if ((c & 0xF0) == 0xE0 && src + 2 < end) {
            uint32_t cp = ((c & 0x0F) << 12) |
                          ((static_cast<unsigned char>(src[1]) & 0x3F) << 6) |
                          (static_cast<unsigned char>(src[2]) & 0x3F);
            *dst++ = static_cast<char16_t>(cp);
            src += 3;
        } else if ((c & 0xF8) == 0xF0 && src + 3 < end) {
            uint32_t cp = ((c & 0x07) << 18) |
                          ((static_cast<unsigned char>(src[1]) & 0x3F) << 12) |
                          ((static_cast<unsigned char>(src[2]) & 0x3F) << 6) |
                          (static_cast<unsigned char>(src[3]) & 0x3F);
            cp -= 0x10000;
            *dst++ = static_cast<char16_t>(0xD800 | (cp >> 10));
            *dst++ = static_cast<char16_t>(0xDC00 | (cp & 0x3FF));
            src += 4;
        } else {
            *dst++ = static_cast<char16_t>(0xFFFD);
            src += 1;
        }
    }
    *dst = u'\0';

    if (out_len != nullptr) {
        *out_len = static_cast<size_t>(dst - ret);
    }
    return ret;
}

// SC-02G Marshmallow libsec-ril.so calls pthread_mutexattr_settype() on an
// uninitialized stack pthread_mutexattr_t inside List::InitList() without
// calling pthread_mutexattr_init() first. On Android 9+ bionic, stale bits
// (e.g. PTHREAD_PRIO_INHERIT | PTHREAD_PROCESS_SHARED) make pthread_mutex_init()
// return EINVAL and leave a non-recursive mutex, causing a self-deadlock in
// PowerManager::Initialize() -> Registrant::IsExist() -> List::StartIteration().
extern "C" int pthread_mutexattr_settype(pthread_mutexattr_t* attr, int type) {
    using SetTypeFn = int (*)(pthread_mutexattr_t*, int);
    static SetTypeFn real_settype =
        reinterpret_cast<SetTypeFn>(dlsym(RTLD_NEXT, "pthread_mutexattr_settype"));
    if (attr != nullptr) {
        pthread_mutexattr_init(attr);
    }
    if (real_settype != nullptr && real_settype != &pthread_mutexattr_settype) {
        return real_settype(attr, type);
    }
    return 0;
}
