/// Pure-Dart numeric Semantic Version comparator (`major.minor.patch`).
/// Handles leading `v`/`V`, build metadata (`+7`), and prerelease suffixes.
class SemVer implements Comparable<SemVer> {
  const SemVer(this.major, this.minor, this.patch);

  final int major;
  final int minor;
  final int patch;

  static SemVer? tryParse(String raw) {
    var clean = raw.trim();
    if (clean.startsWith('v') || clean.startsWith('V')) {
      clean = clean.substring(1);
    }
    final plusIdx = clean.indexOf('+');
    if (plusIdx >= 0) clean = clean.substring(0, plusIdx);
    final dashIdx = clean.indexOf('-');
    if (dashIdx >= 0) clean = clean.substring(0, dashIdx);

    final parts = clean.split('.');
    if (parts.length < 2 || parts.length > 3) return null;
    final major = int.tryParse(parts[0]);
    final minor = int.tryParse(parts[1]);
    final patch = parts.length == 3 ? int.tryParse(parts[2]) : 0;
    if (major == null || minor == null || patch == null) return null;
    if (major < 0 || minor < 0 || patch < 0) return null;
    return SemVer(major, minor, patch);
  }

  /// Returns true when [candidate] is strictly newer than [current].
  static bool isNewerVersion(String current, String candidate) {
    final c = tryParse(current);
    final n = tryParse(candidate);
    if (c == null || n == null) return false;
    return n.compareTo(c) > 0;
  }

  @override
  int compareTo(SemVer other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  @override
  bool operator ==(Object other) =>
      other is SemVer &&
      major == other.major &&
      minor == other.minor &&
      patch == other.patch;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}

class ReleaseAsset {
  const ReleaseAsset({
    required this.name,
    required this.downloadUrl,
    required this.sizeBytes,
  });

  final String name;
  final String downloadUrl;
  final int sizeBytes;
}

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.tagName,
    required this.version,
    required this.releaseNotes,
    required this.apkFileName,
    required this.apkDownloadUrl,
    required this.apkSizeBytes,
    this.architecture,
    this.sha256DownloadUrl,
  });

  final String tagName;
  final SemVer version;
  final String releaseNotes;
  final String apkFileName;
  final String apkDownloadUrl;
  final int apkSizeBytes;
  final String? architecture;
  final String? sha256DownloadUrl;

  bool get hasChecksum => sha256DownloadUrl != null && sha256DownloadUrl!.isNotEmpty;
}

class InstalledAppVersion {
  const InstalledAppVersion({
    required this.versionName,
    required this.versionCode,
  });

  final String versionName;
  final int versionCode;

  String get displayTag =>
      versionName.startsWith('v') ? versionName : 'v$versionName';
}

class UpdateCancelToken {
  bool _cancelled = false;
  bool get isCancelled => _cancelled;
  void cancel() => _cancelled = true;
}

enum CheckUpdateStatus { upToDate, updateAvailable }

class CheckUpdateResult {
  const CheckUpdateResult({
    required this.status,
    required this.installedVersion,
    this.update,
  });

  final CheckUpdateStatus status;
  final InstalledAppVersion installedVersion;
  final AppUpdateInfo? update;
}

class DownloadedUpdateResult {
  const DownloadedUpdateResult({
    required this.filePath,
    required this.checksumVerified,
    this.checksumNote,
  });

  final String filePath;
  final bool checksumVerified;
  final String? checksumNote;
}
