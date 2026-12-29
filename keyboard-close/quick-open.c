/* Makes the on-screen keyboard appear at once. It starts off the screen, where the compositor asks nobody to draw, so its
 * slide-in stalls until a 1 second safety timer places it. This shortens that one timer; the keyboard itself is unmodified.
 * Loaded by surface-keyboard with LD_PRELOAD. Built by install.sh: tcc -shared -nostdlib */
typedef int (*Func) (void *);
typedef struct { const char *file; void *base; const char *name; void *addr; } Info;
extern int dladdr (const void *, Info *);
extern int strcmp (const char *, const char *);
extern char *strrchr (const char *, int);
extern unsigned g_timeout_add (unsigned, Func, void *);
extern unsigned g_timeout_add_seconds_full (int, unsigned, Func, void *, void *);

unsigned g_timeout_add_seconds (unsigned seconds, Func func, void *data)
{
  Info i; char *n;
  if (seconds == 1 && dladdr ((void *) func, &i) && i.file && (n = strrchr (i.file, '/')) && !strcmp (n, "/phosh-osk-stub"))
    return g_timeout_add (60, func, data);
  return g_timeout_add_seconds_full (0, seconds, func, data, 0);
}
