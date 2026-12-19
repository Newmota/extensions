// Host Berry with Newmota's native pixmat: runs one script. Built by tools/test.py.
#include <cstdio>
extern "C" {
#include "berry.h"
}
#include "services/berry/modules/pixmat/pixmat_module.h"

int main(int argc, char** argv) {
    if (argc != 2) {
        std::fprintf(stderr, "usage: berry <script>\n");
        return 2;
    }
    bvm* vm = be_vm_new();
    if (!newmota::install_pixmat_module(vm))
        return 2;
    int result = be_loadfile(vm, argv[1]);
    if (result == BE_OK)
        result = be_pcall(vm, 0);
    if (result != BE_OK) {
        std::fflush(stdout);
        be_dumpexcept(vm);
    }
    std::fflush(stdout);
    return result == BE_OK ? 0 : 1;
}
