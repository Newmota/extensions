// Berry's platform functions and module table for the host interpreter of tools/test.py.
#include "berry.h"
#include "be_sys.h"
#include <stdio.h>

be_extern_native_module(string);
be_extern_native_module(json);
be_extern_native_module(math);
be_extern_native_module(global);
be_extern_native_module(introspect);

BERRY_LOCAL const bntvmodule_t* const be_module_table[] = {
    &be_native_module(string),
    &be_native_module(json),
    &be_native_module(math),
    &be_native_module(global),
    &be_native_module(introspect),
    NULL,
};
BERRY_LOCAL bclass_array be_class_table = {NULL};
BERRY_API void be_load_custom_libs(bvm* vm) { (void)vm; }

BERRY_API void be_writebuffer(const char* buffer, size_t length) { fwrite(buffer, 1, length, stdout); }
BERRY_API char* be_readstring(char* buffer, size_t size) { return fgets(buffer, (int)size, stdin); }

void* be_fopen(const char* name, const char* modes) { return fopen(name, modes); }
int be_fclose(void* file) { return fclose(file); }
size_t be_fwrite(void* file, const void* buffer, size_t length) { return fwrite(buffer, 1, length, file); }
size_t be_fread(void* file, void* buffer, size_t length) { return fread(buffer, 1, length, file); }
char* be_fgets(void* file, void* buffer, int size) { return fgets(buffer, size, file); }
int be_fseek(void* file, long offset) { return fseek(file, offset, SEEK_SET); }
long int be_ftell(void* file) { return ftell(file); }
long int be_fflush(void* file) { return fflush(file); }
size_t be_fsize(void* file) {
    const long at = ftell(file);
    fseek(file, 0, SEEK_END);
    const long size = ftell(file);
    fseek(file, at, SEEK_SET);
    return (size_t)size;
}
