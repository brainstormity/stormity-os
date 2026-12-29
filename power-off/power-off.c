/* Keeps "Power Off" in the power button's menu active on the lock and login screens.
   The shell (phosh, and phrog for the login screen) switches that button off while locked. Nothing else is changed:
   the shell still asks for confirmation, and every other button follows the shell's own rules.
   Loaded with LD_PRELOAD for those two programs only, and not passed on to the apps they start.
   Everything is looked up at run time, so it is harmless in any program it might end up in.
   Build: tcc -shared -nostdlib -o surface-power-off.so power-off.c */
extern void *dlsym(void *, const char *);
extern int unsetenv(const char *);
extern int strcmp(const char *, const char *);
#define NEXT(name) dlsym((void *)-1l, name)
void g_simple_action_set_enabled(void *action, int on) {
  static void (*real)(void *, int);
  static const char *(*get_name)(void *);
  const char *name;
  if (!real) { real = NEXT("g_simple_action_set_enabled"); get_name = NEXT("g_action_get_name"); unsetenv("LD_PRELOAD"); }
  name = action && get_name ? get_name(action) : 0;
  if (real) real(action, on || (name && !strcmp(name, "poweroff")));
}
