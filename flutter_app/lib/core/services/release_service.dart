import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';

class GithubReleaseInfo {
  final String tagName;
  final String name;
  final String body;
  final String htmlUrl;
  final bool prerelease;

  const GithubReleaseInfo({
    required this.tagName,
    required this.name,
    required this.body,
    required this.htmlUrl,
    required this.prerelease,
  });

  factory GithubReleaseInfo.fromJson(Map<String, dynamic> map) => GithubReleaseInfo(
        tagName: map['tag_name'] as String? ?? '',
        name: map['name'] as String? ?? '',
        body: map['body'] as String? ?? '',
        htmlUrl: map['html_url'] as String? ?? '${AppConfig.githubRepoWebUrl}/releases',
        prerelease: map['prerelease'] as bool? ?? false,
      );
}

class ReleaseAndBetaService extends ChangeNotifier {
  bool isCheckingUpdate = false;
  bool isCheckingBeta = false;
  double betaDownloadProgress = 0;
  bool isDownloadingBeta = false;
  String updateStatusMessage = 'Tap Check for Updates to fetch the latest Gboard Pro release';
  String betaStatusMessage = 'Tap Check Beta Releases to fetch the latest Beta 3 notes';
  GithubReleaseInfo? latestStableRelease;
  GithubReleaseInfo? latestBetaRelease;
  List<String> betaFeatureBullets = const [
    'Classic Material UI default with 3D Liquid Glass UI switch',
    'Dark Mode & AMOLED water-drop orb dome optics and Fresnel rims',
    'Gemini Rambler conversational dictation & mid-sentence correction',
    'AI Writing Tools (Proofread, Friendly, Casual, Pro, Short, Rewrite)',
    'Proactive Undo button, Rounded Keys & Google Sans typography',
  ];

  /// Exact port of Android GboardBetaManager emoji-free bullet parser.
  static List<String> extractBulletFeaturesWithoutEmojis(String markdown) {
    final result = <String>[];
    for (final rawLine in markdown.split('\n')) {
      final line = rawLine.trim();
      if (!line.startsWith('-') && !line.startsWith('*')) continue;
      final noBullet = line.replaceFirst(RegExp(r'^[\-\*]\s*'), '');
      final cleaned = stripEmojis(noBullet).replaceAll('**', '').replaceAll(RegExp(r'\s+'), ' ').trim();
      if (cleaned.isNotEmpty) result.add(cleaned);
    }
    return result;
  }

  static String stripEmojis(String input) {
    final sb = StringBuffer();
    for (final rune in input.runes) {
      final isEmoji = (rune >= 0x1F300 && rune <= 0x1FAFF) ||
          (rune >= 0x2600 && rune <= 0x27BF) ||
          rune == 0xFE0F ||
          rune == 0x200D;
      if (!isEmoji) sb.writeCharCode(rune);
    }
    return sb.toString();
  }

  Future<void> checkLatestStableRelease() async {
    isCheckingUpdate = true;
    updateStatusMessage = 'Connecting to GitHub Releases...';
    notifyListeners();
    try {
      final data = await _fetchJson(AppConfig.githubLatestReleaseApi);
      if (data is Map<String, dynamic>) {
        final rel = GithubReleaseInfo.fromJson(data);
        latestStableRelease = rel;
        updateStatusMessage = 'Latest release: ${rel.name.isEmpty ? rel.tagName : rel.name} (${rel.tagName})';
      } else {
        updateStatusMessage = 'Unable to reach GitHub right now.';
      }
    } catch (_) {
      updateStatusMessage = 'Offline or GitHub rate-limit reached.';
    }
    isCheckingUpdate = false;
    notifyListeners();
  }

  Future<void> checkLatestBetaRelease() async {
    isCheckingBeta = true;
    betaStatusMessage = 'Checking Gboard Pro beta channel...';
    notifyListeners();
    try {
      final data = await _fetchJson(AppConfig.githubReleasesListApi);
      if (data is List) {
        final betas = data
            .whereType<Map<String, dynamic>>()
            .map(GithubReleaseInfo.fromJson)
            .where((r) => r.prerelease || r.tagName.toLowerCase().contains('beta'))
            .toList();
        if (betas.isNotEmpty) {
          latestBetaRelease = betas.first;
          final parsed = extractBulletFeaturesWithoutEmojis(betas.first.body);
          if (parsed.isNotEmpty) betaFeatureBullets = parsed;
          betaStatusMessage = 'Latest beta: ${betas.first.name} (${betas.first.tagName})';
        } else {
          betaStatusMessage = 'You are on the latest ${AppConfig.patchVersion} build.';
        }
      }
    } catch (_) {
      betaStatusMessage = 'Showing offline release notes for ${AppConfig.patchVersion}.';
    }
    isCheckingBeta = false;
    notifyListeners();
  }

  Future<void> simulateBetaPackageDownload() async {
    if (isDownloadingBeta) return;
    isDownloadingBeta = true;
    betaDownloadProgress = 0;
    notifyListeners();
    for (var i = 1; i <= 20; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 65));
      betaDownloadProgress = i / 20.0;
      notifyListeners();
    }
    isDownloadingBeta = false;
    notifyListeners();
  }

  Future<dynamic> _fetchJson(String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 7);
    try {
      final req = await client.getUrl(Uri.parse(url));
      req.headers.set('Accept', 'application/vnd.github+json');
      req.headers.set('User-Agent', 'Gboard-Pro-Flutter-iOS');
      final resp = await req.close().timeout(const Duration(seconds: 8));
      if (resp.statusCode < 200 || resp.statusCode >= 300) return null;
      final body = await resp.transform(utf8.decoder).join();
      return jsonDecode(body);
    } finally {
      client.close(force: true);
    }
  }
}
