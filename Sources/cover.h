static double coverage(void) {
  CGRect display = CGDisplayBounds(CGMainDisplayID());
  if (CGRectIsEmpty(display))
    return 0;
  NSArray *windows = CFBridgingRelease(CGWindowListCopyWindowInfo(
      kCGWindowListOptionOnScreenOnly | kCGWindowListExcludeDesktopElements, kCGNullWindowID));
  uint64_t rows[40] = {0};
  for (NSDictionary *win in windows) {
    if ([win[(id)kCGWindowLayer] intValue] != 0 || [win[(id)kCGWindowAlpha] doubleValue] < .98)
      continue;
    CGRect r;
    if (!CGRectMakeWithDictionaryRepresentation((__bridge CFDictionaryRef)win[(id)kCGWindowBounds],
                                                &r))
      continue;
    r = CGRectIntersection(display, r);
    if (CGRectIsEmpty(r))
      continue;
    int x0 = lround(64 * (CGRectGetMinX(r) - display.origin.x) / display.size.width),
        x1 = lround(64 * (CGRectGetMaxX(r) - display.origin.x) / display.size.width);
    int y0 = lround(40 * (CGRectGetMinY(r) - display.origin.y) / display.size.height),
        y1 = lround(40 * (CGRectGetMaxY(r) - display.origin.y) / display.size.height);
    if (x0 >= x1)
      continue;
    uint64_t mask = (UINT64_MAX << x0) & (UINT64_MAX >> (64 - x1));
    for (int y = y0; y < y1; y++)
      rows[y] |= mask;
  }
  int area = 0;
  for (int y = 0; y < 40; y++)
    area += __builtin_popcountll(rows[y]);
  return area / 2560.;
}
