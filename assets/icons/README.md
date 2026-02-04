# EduLink App Icon

This folder contains the source SVG for the app icon.

## Export to PNG (1024x1024)

Export `edulink_app_icon.svg` to a PNG named `edulink_app_icon.png` at 1024×1024.

- Quick online: https://svg2png.com or https://convertio.co/svg-png/
- Inkscape: File → Export PNG → Size: 1024 × 1024
- Illustrator: Export As → PNG → 1024 × 1024

Place the exported file at:

```
assets/icons/edulink_app_icon.png
```

## Generate platform icons

After the PNG exists, run:

```
flutter pub add flutter_launcher_icons
flutter pub run flutter_launcher_icons:main
```

The configuration is defined in `pubspec.yaml`.
