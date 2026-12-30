import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/work_profile_channel.dart';

class PackageTarget {
  final String id;
  final String name;
  final String format;
  final String packageName;
  final String url;
  final String subtitleHint;

  const PackageTarget({
    required this.id,
    required this.name,
    required this.format,
    required this.packageName,
    required this.url,
    required this.subtitleHint,
  });
}

const kDefaultPackageTargets = <PackageTarget>[
  PackageTarget(
    id: 'proton_latest',
    name: 'Proton APK (Tunggal)',
    format: 'APK',
    packageName: 'ch.protonvpn.android',
    url: '',
    subtitleHint: 'URL belum diisi — isi link APK resmi',
  ),
  PackageTarget(
    id: 'wa_business_apkm',
    name: 'WhatsApp Business (APKM)',
    format: 'APKM',
    packageName: 'com.whatsapp.w4b',
    url: 'https://github.com/AnggazyyZcoder/junvok/releases/download/1.0/com.whatsapp.w4b_2.26.49.78-264907817_4arch_6dpi_fed037189e09f4a9237e74b932fa1535_apkmirror.com.apkm',
    subtitleHint: 'Paket APKM • Multi-split',
  ),
  PackageTarget(
    id: 'super_proxy',
    name: 'Super Proxy (XAPK)',
    format: 'XAPK',
    packageName: 'com.superproxy.app',
    url: 'https://cdn.apkba.com/apks/apps/super-proxy/3.2.2/super_proxy_3.2.2.xapk',
    subtitleHint: 'Paket XAPK • Split + OBB',
  ),
  PackageTarget(
    id: 'aether_proxy',
    name: 'Aether Proxy (XAPK)',
    format: 'XAPK',
    packageName: 'com.aether.proxy',
    url: 'https://github.com/AnggazyyZcoder/wabisnis/releases/download/5.1/Aether+Proxy_1.5.3_APKPure.xapk',
    subtitleHint: 'Paket XAPK • Split',
  ),
];

enum OnboardingStage { intro, consent, loading, dashboard }

class RuangGachaState {
  final bool supported;
  final bool deviceAdminActive;
  final bool profileActive;
  final bool provisioningInProgress;
  final bool hasOtherProfile;
  final OnboardingStage stage;
  final bool isBusy;
  final String statusMessage;
  final Map<String, double> downloadProgress;
  final Map<String, String> downloadInfo;
  final Map<String, String> downloadedPaths;
  final Map<String, bool> downloadingIds;

  const RuangGachaState({
    this.supported = true,
    this.deviceAdminActive = false,
    this.profileActive = false,
    this.provisioningInProgress = false,
    this.hasOtherProfile = false,
    this.stage = OnboardingStage.intro,
    this.isBusy = false,
    this.statusMessage = '',
    this.downloadProgress = const {},
    this.downloadInfo = const {},
    this.downloadedPaths = const {},
    this.downloadingIds = const {},
  });

  bool isDownloaded(PackageTarget t) {
    final p = downloadedPaths[t.id];
    if (p == null || p.isEmpty) return false;
    final f = File(p);
    return f.existsSync() && f.lengthSync() > 1024;
  }

  RuangGachaState copyWith({
    bool? supported,
    bool? deviceAdminActive,
    bool? profileActive,
    bool? provisioningInProgress,
    bool? hasOtherProfile,
    OnboardingStage? stage,
    bool? isBusy,
    String? statusMessage,
    Map<String, double>? downloadProgress,
    Map<String, String>? downloadInfo,
    Map<String, String>? downloadedPaths,
    Map<String, bool>? downloadingIds,
  }) {
    return RuangGachaState(
      supported: supported ?? this.supported,
      deviceAdminActive: deviceAdminActive ?? this.deviceAdminActive,
      profileActive: profileActive ?? this.profileActive,
      provisioningInProgress: provisioningInProgress ?? this.provisioningInProgress,
      hasOtherProfile: hasOtherProfile ?? this.hasOtherProfile,
      stage: stage ?? this.stage,
      isBusy: isBusy ?? this.isBusy,
      statusMessage: statusMessage ?? this.statusMessage,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      downloadInfo: downloadInfo ?? this.downloadInfo,
      downloadedPaths: downloadedPaths ?? this.downloadedPaths,
      downloadingIds: downloadingIds ?? this.downloadingIds,
    );
  }
}

final ruangGachaV16Provider =
    StateNotifierProvider<RuangGachaNotifier, RuangGachaState>(
  (ref) => RuangGachaNotifier(),
);

class RuangGachaNotifier extends StateNotifier<RuangGachaState> {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 25),
    receiveTimeout: const Duration(minutes: 5),
    followRedirects: true,
    maxRedirects: 10,
    headers: {
      'User-Agent': 'Mozilla/5.0 (Linux; Android 14; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36',
      'Accept': '*/*',
    },
  ));
  final Map<String, CancelToken> _tokens = {};

  static const _kPaths = 'rg_v50_paths';
  static const _kInfo = 'rg_v50_info';
  static const _kProg = 'rg_v50_prog';

  RuangGachaNotifier() : super(const RuangGachaState()) {
    WorkProfileChannel.setStatusListener(({
      required bool supported,
      required bool adminActive,
      required bool profileActive,
      required bool provisioningInProgress,
    }) {
      state = state.copyWith(
        supported: supported,
        deviceAdminActive: adminActive,
        profileActive: profileActive,
        provisioningInProgress: provisioningInProgress,
        stage: profileActive
            ? OnboardingStage.dashboard
            : (provisioningInProgress ? OnboardingStage.loading : OnboardingStage.intro),
      );
    });
    _init();
  }

  Future<void> _init() async {
    await _loadPersisted();
    await refreshStatus();
  }

  Future<void> _loadPersisted() async {
    final prefs = await SharedPreferences.getInstance();
    final pathsRaw = prefs.getString(_kPaths);
    final infoRaw = prefs.getString(_kInfo);
    final progRaw = prefs.getString(_kProg);

    Map<String, String> paths = {};
    Map<String, String> info = {};
    Map<String, double> prog = {};

    if (pathsRaw != null) {
      final decoded = Map<String, String>.from(jsonDecode(pathsRaw) as Map);
      decoded.forEach((k, v) {
        final f = File(v);
        if (f.existsSync() && f.lengthSync() > 1024) {
          paths[k] = v;
        }
      });
    }
    if (infoRaw != null) {
      info = Map<String, String>.from(jsonDecode(infoRaw) as Map);
    }
    if (progRaw != null) {
      (jsonDecode(progRaw) as Map).forEach((k, v) {
        prog[k.toString()] = (v as num).toDouble();
      });
    }
    state = state.copyWith(downloadedPaths: paths, downloadInfo: info, downloadProgress: prog);
  }

  Future<void> _savePersisted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPaths, jsonEncode(state.downloadedPaths));
    await prefs.setString(_kInfo, jsonEncode(state.downloadInfo));
    await prefs.setString(_kProg, jsonEncode(state.downloadProgress));
  }

  void setStage(OnboardingStage s) => state = state.copyWith(stage: s);

  Future<void> refreshStatus() async {
    final st = await WorkProfileChannel.getWorkProfileStatus();
    final supported = st['supported'] ?? true;
    final admin = st['deviceAdminActive'] ?? false;
    final active = st['profileActive'] ?? false;
    final prov = st['provisioningInProgress'] ?? false;
    final other = st['hasOtherProfile'] ?? false;

    OnboardingStage nextStage;
    if (active) {
      nextStage = OnboardingStage.dashboard;
    } else if (prov) {
      nextStage = OnboardingStage.loading;
    } else if (state.stage == OnboardingStage.consent) {
      nextStage = OnboardingStage.consent;
    } else {
      nextStage = OnboardingStage.intro;
    }

    state = state.copyWith(
      supported: supported,
      deviceAdminActive: admin,
      profileActive: active,
      provisioningInProgress: prov,
      hasOtherProfile: other,
      stage: nextStage,
    );
  }

  Future<void> startWorkProfileSetup() async {
    if (!state.supported) {
      state = state.copyWith(statusMessage: 'Perangkat tidak mendukung Profil Kerja Android.');
      return;
    }
    state = state.copyWith(
      stage: OnboardingStage.loading,
      isBusy: true,
      statusMessage: 'Menyiapkan ruang clone & profil kerja...',
    );
    final ok = await WorkProfileChannel.startWorkProfileSetup();
    state = state.copyWith(
      isBusy: false,
      statusMessage: ok
          ? 'Ikuti layar aktivasi sistem Android untuk menyelesaikan Profil Kerja.'
          : 'Tidak dapat membuka provisioning otomatis. Coba tombol Pengaturan.',
    );
    await refreshStatus();
  }

  Future<void> openFallbackSettings() async {
    await WorkProfileChannel.openFallbackSettings();
  }

  Future<void> removeWorkProfile() async {
    state = state.copyWith(isBusy: true, statusMessage: 'Menghapus Profil Kerja...');
    final ok = await WorkProfileChannel.removeWorkProfile();
    state = state.copyWith(
      isBusy: false,
      profileActive: false,
      stage: OnboardingStage.intro,
      statusMessage: ok ? 'Profil Kerja dihapus. Siap mulai baru.' : 'Membuka pengaturan Profil Kerja.',
    );
    await refreshStatus();
  }

  void cancelDownload(String id) {
    _tokens.remove(id)?.cancel('Dibatalkan');
    final dl = Map<String, bool>.from(state.downloadingIds)..[id] = false;
    final info = Map<String, String>.from(state.downloadInfo)..[id] = 'Dibatalkan';
    state = state.copyWith(downloadingIds: dl, downloadInfo: info);
  }

  Future<void> downloadOnce(PackageTarget target) async {
    if (state.isDownloaded(target)) {
      state = state.copyWith(statusMessage: '${target.name} sudah terunduh, langsung tekan Instal.');
      return;
    }
    if (target.url.isEmpty || (!target.url.startsWith('https://') && !target.url.startsWith('http://'))) {
      state = state.copyWith(statusMessage: 'URL ${target.name} belum dikonfigurasi.');
      return;
    }
    final token = CancelToken();
    _tokens[target.id] = token;
    final dl = Map<String, bool>.from(state.downloadingIds)..[target.id] = true;
    final prog = Map<String, double>.from(state.downloadProgress)..[target.id] = 0.0;
    final info = Map<String, String>.from(state.downloadInfo)..[target.id] = 'Menghubungkan server...';
    state = state.copyWith(downloadingIds: dl, downloadProgress: prog, downloadInfo: info, statusMessage: '');

    try {
      Directory baseDir;
      try {
        baseDir = await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
      } catch (_) {
        baseDir = await getApplicationDocumentsDirectory();
      }
      final dir = Directory('${baseDir.path}/downloads')..createSync(recursive: true);
      final outPath = '${dir.path}/${target.id}.${target.format.toLowerCase()}';
      final tmpFile = File(outPath);
      if (tmpFile.existsSync()) tmpFile.deleteSync();
      final sw = Stopwatch()..start();

      await _dio.download(
        target.url,
        outPath,
        cancelToken: token,
        onReceiveProgress: (recv, total) {
          final sec = sw.elapsedMilliseconds / 1000.0;
          final bps = sec > 0 ? recv / sec : 0.0;
          final spd = bps >= 1048576
              ? '${(bps / 1048576).toStringAsFixed(2)} MB/s'
              : '${(bps / 1024).toStringAsFixed(0)} KB/s';
          final p = total > 0 ? (recv / total).clamp(0.0, 1.0) : 0.0;
          final dlMb = recv / 1048576;
          final totMb = total > 0 ? total / 1048576 : 0.0;
          final uProg = Map<String, double>.from(state.downloadProgress)..[target.id] = p;
          final uInfo = Map<String, String>.from(state.downloadInfo)
            ..[target.id] = total > 0
                ? '${dlMb.toStringAsFixed(1)} / ${totMb.toStringAsFixed(1)} MB (${(p * 100).round()}%) • $spd'
                : '${dlMb.toStringAsFixed(1)} MB • $spd';
          state = state.copyWith(downloadProgress: uProg, downloadInfo: uInfo);
        },
      );

      final doneFile = File(outPath);
      if (!doneFile.existsSync() || doneFile.lengthSync() <= 1024) {
        throw Exception('File hasil unduhan kosong atau tidak valid');
      }

      _tokens.remove(target.id);
      final uPaths = Map<String, String>.from(state.downloadedPaths)..[target.id] = outPath;
      final uDl = Map<String, bool>.from(state.downloadingIds)..[target.id] = false;
      final uProg = Map<String, double>.from(state.downloadProgress)..[target.id] = 1.0;
      final uInfo = Map<String, String>.from(state.downloadInfo)
        ..[target.id] = 'Selesai (${(doneFile.lengthSync() / 1048576).toStringAsFixed(1)} MB) • Siap Instal';
      state = state.copyWith(
        downloadedPaths: uPaths,
        downloadingIds: uDl,
        downloadProgress: uProg,
        downloadInfo: uInfo,
        statusMessage: 'Selesai diunduh: ${target.name}',
      );
      await _savePersisted();
    } on DioException catch (e) {
      _tokens.remove(target.id);
      if (CancelToken.isCancel(e)) return;
      final code = e.response?.statusCode;
      final msg = code != null ? 'HTTP $code' : (e.message ?? e.type.name);
      final uDl = Map<String, bool>.from(state.downloadingIds)..[target.id] = false;
      final uInfo = Map<String, String>.from(state.downloadInfo)..[target.id] = 'Gagal ($msg) • Coba lagi';
      state = state.copyWith(downloadingIds: uDl, downloadInfo: uInfo, statusMessage: 'Gagal unduh ${target.name}: $msg');
    } catch (e) {
      _tokens.remove(target.id);
      final uDl = Map<String, bool>.from(state.downloadingIds)..[target.id] = false;
      final uInfo = Map<String, String>.from(state.downloadInfo)..[target.id] = 'Gagal mengunduh';
      state = state.copyWith(downloadingIds: uDl, downloadInfo: uInfo, statusMessage: 'Gagal unduh ${target.name}: $e');
    }
  }

  Future<void> installToWorkProfile(PackageTarget target) async {
    final path = state.downloadedPaths[target.id] ?? '';
    state = state.copyWith(isBusy: true, statusMessage: 'Menginstal ${target.name} ke Profil Kerja...');
    final ok = await WorkProfileChannel.installAppToWorkProfile(
      packageName: target.packageName,
      apkPath: path,
    );
    final sessionOk = ok || (path.isNotEmpty && await WorkProfileChannel.installBundleSession(path));
    state = state.copyWith(
      isBusy: false,
      statusMessage: sessionOk
          ? 'Instalasi ${target.name} dikirim ke sistem.'
          : 'Belum ada file APK valid atau izin Profil Kerja belum aktif.',
    );
  }
}
