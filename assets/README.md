# Assets Folder

This folder contains app assets like images and icons.

## Structure

```
assets/
├── images/          # App images (logo, splash, etc.)
└── icons/           # Custom icon files
```

## Adding Assets

1. Place files in appropriate folders
2. Make sure they're listed in `pubspec.yaml` under `assets:`
3. Reference in code:

```dart
// For images
Image.asset('assets/images/logo.png')

// For icons (SVG)
SvgPicture.asset('assets/icons/custom_icon.svg')
```

## Recommended Assets to Add

### Images:
- `logo.png` - App logo (512x512 px)
- `splash.png` - Splash screen image
- `placeholder.png` - Placeholder for missing images

### Icons:
- Custom icons in SVG format
- School/education related icons

## Image Guidelines

- **Format:** PNG for raster, SVG for vectors
- **Size:** Optimize for mobile (compress images)
- **Naming:** Use lowercase with underscores (e.g., `school_logo.png`)
- **Organization:** Group related assets in subfolders
