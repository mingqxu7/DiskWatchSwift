# DiskWatch

A lightweight macOS menu bar app that monitors disk space and alerts you when free space falls below a configurable threshold.

## Features

- Displays free disk space in the menu bar
- Warning icon when space is low
- Configurable threshold alerts
- Manual "Check Now" option
- Persistent settings via UserDefaults

## Requirements

- macOS 13.0+
- Swift 5.9+

## Building

```bash
swift build
```

## Running

Create the app bundle and launch:

```bash
mkdir -p .build/debug/DiskWatch.app/Contents/MacOS
cp .build/debug/DiskWatch .build/debug/DiskWatch.app/Contents/MacOS/
cp DiskWatch/Info.plist .build/debug/DiskWatch.app/Contents/
open .build/debug/DiskWatch.app
```

## Usage

1. Click the disk icon in the menu bar to see current free space
2. Click "Set Threshold..." to configure the warning threshold (default: 20 GB)
3. Click "Check Now" to manually check disk space
4. You'll receive an alert when free space drops below the threshold
