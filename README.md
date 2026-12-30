# Ruang Gacha (v51)

Build & Verifikasi:
```bash
cd ruang-gacha
flutter clean && flutter pub get
mkdir -p "$PWD/out/symbols"
flutter build apk --release --split-per-abi --no-tree-shake-icons --obfuscate --split-debug-info="$PWD/out/symbols"
ls -lh build/app/outputs/flutter-apk/*.apk
```
