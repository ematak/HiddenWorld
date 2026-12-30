/// A city that can be downloaded, as the list on the internet tells it.
class PackOffer {
  const PackOffer({
    required this.id,
    required this.title,
    required this.version,
    required this.url,
    required this.bytes,
    required this.sha256,
  });

  /// Null for an entry this version of the game cannot use: a newer format,
  /// or one with something missing.
  static PackOffer? tryParse(Object? raw, {bool plainHttp = false}) {
    if (raw is! Map<String, dynamic> || raw['format'] != packFormat) {
      return null;
    }
    final url = Uri.tryParse('${raw['url']}');
    if (raw
        case {
          'id': final String id,
          'title': final String title,
          'version': final int version,
          'bytes': final int bytes,
          'sha256': final String sha256,
        }
        when _id.hasMatch(id) && _sha.hasMatch(sha256) && version > 0) {
      if (bytes <= 0 || url == null) return null;
      if (url.scheme != 'https' && !(plainHttp && url.scheme == 'http')) {
        return null;
      }
      return PackOffer(
        id: id,
        title: title,
        version: version,
        url: url,
        bytes: bytes,
        sha256: sha256,
      );
    }
    return null;
  }

  /// The form of a pack this version of the game reads. A pack that needs
  /// something new, such as another kind of level, gets a higher one.
  static const int packFormat = 1;

  /// The id names files on the phone.
  static final RegExp _id = RegExp(r'^[a-z0-9_]+$');
  static final RegExp _sha = RegExp(r'^[0-9a-f]{64}$');

  final String id;
  final String title;
  final int version;
  final Uri url;
  final int bytes;
  final String sha256;

  /// The size, for the player.
  String get size => '${(bytes / (1024 * 1024)).ceil()} MB';
}
