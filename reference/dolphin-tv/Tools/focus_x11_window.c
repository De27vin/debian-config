#include <X11/Xlib.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
  if (argc != 2) {
    fprintf(stderr, "usage: %s WINDOW_ID\n", argv[0]);
    return 2;
  }
  char *end = NULL;
  unsigned long id = strtoul(argv[1], &end, 0);
  if (!end || *end != '\0') {
    fprintf(stderr, "invalid window id\n");
    return 2;
  }
  Display *display = XOpenDisplay(NULL);
  if (!display) {
    fprintf(stderr, "cannot open X display\n");
    return 1;
  }
  Window window = (Window)id;
  XRaiseWindow(display, window);
  XSetInputFocus(display, window, RevertToParent, CurrentTime);
  XFlush(display);
  XCloseDisplay(display);
  return 0;
}
