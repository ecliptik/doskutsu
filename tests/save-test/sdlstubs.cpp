// The three SDL calls profile.cpp makes, so the test needs no SDL build.
#include <cstdint>
#include <cstdlib>
extern "C" void *SDL_malloc(size_t n) { return malloc(n); }
extern "C" void SDL_free(void *p) { free(p); }
extern "C" uint64_t SDL_GetTicksNS(void) { return 0; }
// What settings.cpp needs from input.cpp.
#include "input.h"
#include <cstring>
int ACCEPT_BUTTON, DECLINE_BUTTON;
in_action input_get_mapping(int) { in_action a; memset(&a, 0, sizeof(a)); return a; }
void input_set_mappings(in_action *) {}
