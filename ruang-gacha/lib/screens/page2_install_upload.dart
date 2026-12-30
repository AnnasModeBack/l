import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/ruang_gacha_v16_provider.dart';
import '../widgets/video_guide_card.dart';

class Page2InstallUpload extends ConsumerWidget {
  final VoidCallback onDestroyedGoPage1;
  const Page2InstallUpload({super.key, required this.onDestroyedGoPage1});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(ruangGachaV16Provider);
    final notifier = ref.read(ruangGachaV16Provider.notifier);

    const bgCard = Color(0xFF171A21);
    const borderSoft = Color(0xFF2C3240);
    const lavender = Color(0xFFD6E2FF);
    const muted = Color(0xFF9FB3D9);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const VideoGuideCard(
          title: 'RUANG GACHA • BANNER APK',
          subtitle: 'intro_video_2.mp4 • Instalasi langsung ke Profil Kerja',
          accent: lavender,
        ),
        const SizedBox(height: 14),
        ...kDefaultPackageTargets.map((target) {
          final isDownloading = state.downloadingIds[target.id] == true;
          final alreadyDownloaded = state.isDownloaded(target);
          final progress = state.downloadProgress[target.id];
          final info = state.downloadInfo[target.id] ?? target.subtitleHint;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: bgCard,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: borderSoft, width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        target.name,
                        style: const TextStyle(
                          fontFamily: 'Orbitron',
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF23252A),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        target.format,
                        style: const TextStyle(
                          fontFamily: 'ShareTechMono',
                          color: lavender,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  info,
                  style: const TextStyle(
                    fontFamily: 'ShareTechMono',
                    color: muted,
                    fontSize: 11,
                  ),
                ),
                if (isDownloading && progress != null) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: progress,
                    color: lavender,
                    backgroundColor: const Color(0xFF23252A),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: isDownloading
                          ? OutlinedButton(
                              onPressed: () => notifier.cancelDownload(target.id),
                              child: const Text('Batal'),
                            )
                          : ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: alreadyDownloaded ? const Color(0xFF23252A) : lavender,
                                foregroundColor: alreadyDownloaded ? lavender : const Color(0xFF121316),
                              ),
                              onPressed: alreadyDownloaded ? null : () => notifier.downloadOnce(target),
                              child: Text(alreadyDownloaded ? 'Sudah Diunduh' : 'Download'),
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: muted,
                          foregroundColor: const Color(0xFF121316),
                        ),
                        onPressed: state.isBusy ? null : () => notifier.installToWorkProfile(target),
                        child: const Text('Instal di Profil Kerja'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        if (state.statusMessage.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              state.statusMessage,
              style: const TextStyle(
                fontFamily: 'ShareTechMono',
                color: lavender,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }
}
