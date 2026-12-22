#include "ResourceManager.h"
// Only what profile.cpp and misc.cpp link against: saves live in the current directory, no mod.
alignas(ResourceManager) static char rm[sizeof(ResourceManager)];
ResourceManager *ResourceManager::getInstance() { return reinterpret_cast<ResourceManager *>(rm); }
std::string ResourceManager::getPrefPath(const std::string &f) { return f; }
bool ResourceManager::isMod() { return false; }
Mod &ResourceManager::mod() { static Mod m; return m; }
std::vector<std::string> &ResourceManager::languages() { static std::vector<std::string> l(1, "english"); return l; }
