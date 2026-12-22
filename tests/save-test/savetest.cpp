// Host test of the real profile.cpp / misc.cpp (patch 0340). File calls go through
// --wrap, so any one of them can fail, or the "machine" can stop right before it.
#include "profile.h"
#include "settings.h"
#include "ResourceManager.h"
#include "common/misc.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iterator>
#include <string>
#include <sys/stat.h>
#ifndef __DJGPP__
#include <sys/wait.h>
#endif
#include <unistd.h>
static int step, cut_at = -1, fail_at = -1, checks, bad;
static bool armed;
static bool hit() { if (!armed) return false; ++step; if (step == cut_at) _exit(42); return step == fail_at; }
extern "C" {
FILE *__real_fopen(const char *, const char *);
FILE *__wrap_fopen(const char *a, const char *b) { return hit() ? nullptr : __real_fopen(a, b); }
#ifndef __DJGPP__
FILE *__real_fopen64(const char *, const char *); FILE *__wrap_fopen64(const char *a, const char *b) { return hit() ? nullptr : __real_fopen64(a, b); }
#endif
int __real_fflush(FILE *); int __wrap_fflush(FILE *f) {
  if (!hit()) return __real_fflush(f);
#ifdef __DJGPP__
  if (f) f->_flag |= 0200;   // a failed flush sets the error flag; DJGPP's fseek() relies on it
#endif
  return EOF; }
int __real_fsync(int); int __wrap_fsync(int f) { return hit() ? -1 : __real_fsync(f); }
int __real_fclose(FILE *); int __wrap_fclose(FILE *f) { bool h = hit(); int r = __real_fclose(f); return h ? EOF : r; }
int __real_rename(const char *, const char *);
int __wrap_rename(const char *a, const char *b) {
  if (hit()) return -1;
  if (access(b, F_OK) == 0) { if (fail_at < 0) { printf("  rename onto an existing file: DOS would refuse\n"); ++bad; } return -1; }
  return __real_rename(a, b); }
int __real_remove(const char *); int __wrap_remove(const char *a) { return hit() ? -1 : __real_remove(a); }
bool io_audit_enabled(void) { return false; }
void io_audit_emit(const char *, const char *, long, unsigned long long) {}
}
static void ok(bool c, const char *what) { ++checks; if (!c) { ++bad; printf("FAIL %s (cut %d, fail %d)\n", what, cut_at, fail_at); } }
static std::string slurp(const char *f) { std::ifstream i(f, std::ios::binary); return {std::istreambuf_iterator<char>(i), {}}; }
static void put(const char *f, const std::string &s) { std::ofstream(f, std::ios::binary) << s; }
static void clean() { for (auto f : {"profile.dat", "profile.tmp", "profile.bak"}) unlink(f); }
static Profile mk(int hp) { Profile p; p.stage = 13; p.songno = 8; p.px = 1000; p.py = 2000; p.pdir = 0; p.hp = hp; p.maxhp = 50;
  p.weapons[2].hasWeapon = true; p.weapons[2].level = 1; p.weapons[2].ammo = 5; p.weapons[2].maxammo = 9; p.wpnOrder.push_back(2); p.curWeapon = 2;
  p.inventory[0] = 7; p.ninventory = 1; p.num_teleslots = 1; p.teleslots[0].slotno = 3; p.teleslots[0].scriptno = 4;
  for (int i = 0; i < NUM_GAMEFLAGS; i += 7) p.flags[i] = true; return p; }
static int loaded() { static Profile q; q = Profile(); return profile_load("profile.dat", &q) ? -1 : q.hp; }
static bool save(int hp) { static Profile p; p = mk(hp); return profile_save("profile.dat", &p); }
int main(int argc, char **argv) {
  if (argc > 1 && !strcmp(argv[1], "FULL")) {   // current directory: a full disk with a good save on it
    std::string before = slurp("profile.dat"); ok(loaded() >= 0, "the old save loads");
    ok(save(22), "full disk reports failure"); ok(slurp("profile.dat") == before, "old save untouched"); ok(access("profile.tmp", F_OK) && access("profile.bak", F_OK), "nothing left over");
    printf("%d checks, %d failed\n", checks, bad); return bad != 0; }
  clean();
  ok(!save(11), "plain save"); ok(loaded() == 11, "plain load");
  std::string A = slurp("profile.dat"); ok(A.size() == PROFILE_LENGTH, "length");
  if (argc > 1) { put(argv[1], A); }
  ok(!save(22) && loaded() == 22, "save over an old one"); ok(access("profile.tmp", F_OK) && access("profile.bak", F_OK), "nothing left over");
  std::string B = slurp("profile.dat");
  int cuts = 0, fails = 0, na = 0, nb = 0;
  for (int first = 0; first < 2; ++first) {
#ifndef __DJGPP__
    for (cut_at = 1;; ++cut_at) {                     // the machine stops before step N
      clean(); if (!first) put("profile.dat", A);
      pid_t p = fork(); if (!p) { armed = true; save(22); _exit(0); }
      int st; waitpid(p, &st, 0); if (WEXITSTATUS(st) != 42) break;
      ++cuts; int h = loaded();
      if (!first) { ok(h == 11 || h == 22, "a good save after a stop"); h == 11 ? ++na : ++nb; ok(!save(33) && loaded() == 33, "next save works"); ok(access("profile.tmp", F_OK) && access("profile.bak", F_OK), "tidy again"); }
      else ok(h == 22 || h == -1, "first save: new one or none");
    }
#endif
    cut_at = -1;
    for (fail_at = 1;; ++fail_at) {                   // step N reports an error
      clean(); if (!first) put("profile.dat", A);
      step = 0; armed = true; bool r = save(22); armed = false; if (step < fail_at) break;
      ++fails; int h = loaded();
      if (r) ok(first ? h == -1 : h == 11, "failed save leaves the old one"); else ok(h == 22, "reported good is good");
    }
    fail_at = -1;
  }
  printf("stopped at %d points (old save %d, new save %d), %d failing calls\n", cuts, na, nb, fails);
  // every short length must be refused without ending the program
  for (size_t n = 0; n < A.size(); n += (n < 600 ? 1 : 37)) { clean(); put("profile.dat", A.substr(0, n)); ok(loaded() == -1, "short file refused"); }
  clean(); put("profile.dat", std::string(5, 0)); put("profile.bak", A); ok(loaded() == 11, "damaged save, good backup");
  clean(); put("profile.bak", A); ok(ProfileExists(0), "found through the backup");
  clean(); put("profile.dat", A); chmod("profile.dat", 0444); ok(save(22), "read-only file reports failure"); ok(loaded() == 11, "read-only file unchanged"); chmod("profile.dat", 0644);
  clean(); ok(!ProfileExists(0) && loaded() == -1, "no file");
  clean();
#ifndef __DJGPP__
  // settings.dat goes the same way (patch 0342)
  auto sclean = [] { for (auto f : {"settings.dat", "settings.tmp", "settings.bak"}) unlink(f); };
  auto slot = [] { normal_settings.last_save_slot = 99; return settings_load() ? -1 : normal_settings.last_save_slot; };
  auto ssave = [](int n) { normal_settings.last_save_slot = n; return settings_save(); };
  sclean(); settings_load(); ok(!ssave(1) && slot() == 1, "settings: save and load");
  std::string S = slurp("settings.dat"); ok(S.size() == sizeof(Settings), "settings: length");
  int scuts = 0, sfails = 0;
  for (cut_at = 1;; ++cut_at) {
    sclean(); put("settings.dat", S);
    pid_t p = fork(); if (!p) { step = 0; armed = true; ssave(2); _exit(0); }
    int st; waitpid(p, &st, 0); if (WEXITSTATUS(st) != 42) break;
    ++scuts; int n = slot(); ok(n == 1 || n == 2, "settings: good after a stop");
  }
  cut_at = -1;
  for (fail_at = 1;; ++fail_at) {
    sclean(); put("settings.dat", S); step = 0; armed = true; bool r = ssave(2); armed = false; if (step < fail_at) break;
    ++sfails; ok(slot() == (r ? 1 : 2), "settings: a failed save keeps the old file");
  }
  fail_at = -1;
  sclean(); put("settings.dat", S.substr(0, 100)); ok(slot() == -1, "settings: short file refused");
  sclean();
  printf("settings: stopped at %d points, %d failing calls\n", scuts, sfails);
#endif
  printf("%d checks, %d failed\n", checks, bad); return bad != 0; }
