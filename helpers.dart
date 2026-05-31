class AppHelpers {
  static String sanitizeInput(String s) =>
      s.replaceAll(RegExp(r'[<>"\'\\]'), '').trim();
}
