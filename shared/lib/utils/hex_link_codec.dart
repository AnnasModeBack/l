class HexLinkCodec {
  static String encode(String plain) {
    final bytes = plain.codeUnits;
    final buf = StringBuffer();
    for (final b in bytes) {
      buf.write((b & 0xff).toRadixString(16).padLeft(2, '0'));
    }
    return buf.toString();
  }

  static String decode(String hex) {
    final clean = hex.trim();
    if (clean.isEmpty || clean.length.isOdd) return '';
    final out = <int>[];
    for (var i = 0; i < clean.length; i += 2) {
      final v = int.tryParse(clean.substring(i, i + 2), radix: 16);
      if (v == null) return '';
      out.add(v);
    }
    return String.fromCharCodes(out);
  }
}
