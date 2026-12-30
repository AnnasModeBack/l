import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/ruang_gacha_v16_provider.dart';
import '../widgets/video_guide_card.dart';

class Page1WorkProfileSetup extends ConsumerWidget {
  const Page1WorkProfileSetup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(ruangGachaV16Provider);
    final notifier = ref.read(ruangGachaV16Provider.notifier);

    const bgCard = Color(0xFF171A21);
    const borderSoft = Color(0xFF2C3240);
    const lavender = Color(0xFFD6E2FF);
    const muted = Color(0xFF9FB3D9);

    BoxDecoration cardDeco() => BoxDecoration(
          color: bgCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderSoft, width: 1.2),
        );

    final topVideoCard = const Padding(
      padding: EdgeInsets.only(bottom: 14),
      child: VideoGuideCard(
        title: 'RUANG GACHA • PROFIL KERJA',
        subtitle: 'intro_video.mp4 • Siapkan profil kerja otomatis',
        accent: lavender,
      ),
    );

    if (state.stage == OnboardingStage.dashboard && state.profileActive) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          topVideoCard,
          Container(
            padding: const EdgeInsets.all(20),
            decoration: cardDeco(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'STATUS PROFIL KERJA',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    color: lavender,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  state.deviceAdminActive
                      ? 'Profil Kerja Aktif • Device Admin Aktif'
                      : 'Profil Kerja Aktif',
                  style: const TextStyle(
                    fontFamily: 'ShareTechMono',
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: cardDeco(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'KEBIJAKAN ADMIN / HAPUS PROFIL',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    color: lavender,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Data dalam profil kerja Anda dapat dilihat oleh admin IT Anda.',
                  style: TextStyle(
                    fontFamily: 'ShareTechMono',
                    color: muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFF8FAB),
                    side: const BorderSide(color: Color(0xFFFF8FAB)),
                  ),
                  onPressed: state.isBusy ? null : notifier.removeWorkProfile,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Hapus Profil Kerja'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (state.stage == OnboardingStage.loading) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          topVideoCard,
          Container(
            padding: const EdgeInsets.all(24),
            decoration: cardDeco(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: lavender),
                const SizedBox(height: 16),
                const Text(
                  'Menyiapkan profil kerja...',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    color: lavender,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                if (state.statusMessage.isNotEmpty)
                  Text(
                    state.statusMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'ShareTechMono',
                      color: muted,
                      fontSize: 12,
                    ),
                  ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: notifier.refreshStatus,
                  child: const Text('Cek Status Profil Kerja', style: TextStyle(color: muted)),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (state.stage == OnboardingStage.consent) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          topVideoCard,
          Container(
            padding: const EdgeInsets.all(22),
            decoration: cardDeco(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PERSETUJUAN PROFIL KERJA',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    color: lavender,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Data dalam profil kerja Anda dapat dilihat oleh admin IT Anda.',
                  style: TextStyle(
                    fontFamily: 'ShareTechMono',
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: lavender,
                      foregroundColor: const Color(0xFF121316),
                    ),
                    onPressed: notifier.startWorkProfileSetup,
                    child: const Text('Berikutnya', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        topVideoCard,
        Container(
          padding: const EdgeInsets.all(24),
          decoration: cardDeco(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Mari siapkan profil kerja Anda',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  color: lavender,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                state.hasOtherProfile
                    ? 'Profil sekunder lain terdeteksi (mis. Dual Apps). Profil Kerja Ruang Gacha belum aktif — klik Mulai untuk menyiapkan.'
                    : (state.supported
                        ? 'Siap diproses secara otomatis melalui kebijakan resmi Android.'
                        : 'Perangkat tidak mendukung Profil Kerja.'),
                style: const TextStyle(
                  fontFamily: 'ShareTechMono',
                  color: muted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: lavender,
                    foregroundColor: const Color(0xFF121316),
                  ),
                  onPressed: state.supported ? () => notifier.setStage(OnboardingStage.consent) : null,
                  child: const Text('Mulai', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
              if (state.statusMessage.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  state.statusMessage,
                  style: const TextStyle(
                    fontFamily: 'ShareTechMono',
                    color: lavender,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
