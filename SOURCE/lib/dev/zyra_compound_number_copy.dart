// Frozen compound-number direction spans for two source-owned ratio keys.
// Exact locale-value hashes and UTF-16 offsets; never infer from member text.
typedef ZyraCompoundNumberSpan = ({int start, int end, String token});
typedef ZyraCompoundNumberProjection = ({
  String sha256,
  List<ZyraCompoundNumberSpan> spans,
});
const zyraCompoundNumberSpans = <String, Map<String, ZyraCompoundNumberProjection>>{
  "ar": {
    "Preferences {0}/{1}": (
      sha256:
          "5ba666fbe2ce2861246309eccd87fe51358e7fa5a6023c799afec68ccbfdc172",
      spans: [(start: 10, end: 17, token: "{0}/{1}")],
    ),
    "{0} / {1}": (
      sha256:
          "eb91f332fc67a35f84b8c870dd3c4961801dc506d0af24433934a6c434a8751c",
      spans: [(start: 0, end: 9, token: "{0} / {1}")],
    ),
  },
  "ur": {
    "Preferences {0}/{1}": (
      sha256:
          "27c66f776c8ab369c8928b69c25acc890123e016974450bc0e8735c729fe9a92",
      spans: [(start: 8, end: 15, token: "{0}/{1}")],
    ),
    "{0} / {1}": (
      sha256:
          "eb91f332fc67a35f84b8c870dd3c4961801dc506d0af24433934a6c434a8751c",
      spans: [(start: 0, end: 9, token: "{0} / {1}")],
    ),
  },
  "fa": {
    "Preferences {0}/{1}": (
      sha256:
          "27c66f776c8ab369c8928b69c25acc890123e016974450bc0e8735c729fe9a92",
      spans: [(start: 8, end: 15, token: "{0}/{1}")],
    ),
    "{0} / {1}": (
      sha256:
          "eb91f332fc67a35f84b8c870dd3c4961801dc506d0af24433934a6c434a8751c",
      spans: [(start: 0, end: 9, token: "{0} / {1}")],
    ),
  },
  "ps": {
    "Preferences {0}/{1}": (
      sha256:
          "6131079743831c5fc63584bfb5dc76c0a56606babc4158bdb39883bff8f54631",
      spans: [(start: 12, end: 19, token: "{0}/{1}")],
    ),
    "{0} / {1}": (
      sha256:
          "eb91f332fc67a35f84b8c870dd3c4961801dc506d0af24433934a6c434a8751c",
      spans: [(start: 0, end: 9, token: "{0} / {1}")],
    ),
  },
};
