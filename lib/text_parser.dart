class TextParser {
  static String? parseIdNumber(String text) {
    final idNumberRegex = RegExp(r'[A-Z]{1}[0-9]{8}');
    final idNumberMatch = idNumberRegex.firstMatch(text);
    return idNumberMatch?.group(0);
  }

  static String? parseFamilyId(String text) {
    final familyIdRegex = RegExp(r'.{16}:');
    final familyIdMatch = familyIdRegex.firstMatch(text);
    final familyId = familyIdMatch?.group(0);
    return familyId?.substring(0, familyId.length - 1);
  }
}
