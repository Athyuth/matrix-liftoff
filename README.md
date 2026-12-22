<div align="center">

# Matrix Liftoff

**A live wallpaper that gives your Mac a break when you get to work.**

macOS 13+ &nbsp; · &nbsp; Objective-C &nbsp; · &nbsp; AVFoundation &nbsp; · &nbsp; Local playback

[Download the wallpaper](#avengers-in-4k) &nbsp; / &nbsp; [Build](#build) &nbsp; / &nbsp; [Controls](#controls) &nbsp; / &nbsp; [Performance](#performance)

</div>

---

Matrix Liftoff plays your own silent video behind the desktop icons on your main display. Switch to another app and the video pauses. Return to the desktop and it picks up where you left off.

The player uses a native macOS video layer. It keeps the source resolution and frame rate, scales to fill your screen, and crops the edges if the aspect ratios differ.

## Avengers in 4K

**[Download Avengers-4K.mp4](https://github.com/Athyuth/matrix-liftoff/releases/download/v1.0.0/Avengers-4K.mp4)** · 316 MB · 3840 × 2160 · 48 fps · 51.25 seconds

Iron Man lifts off, Spider-Man swings through, Captain America dissolves into code, and Thor calls down lightning before the loop begins again.

The [GitHub release](https://github.com/Athyuth/matrix-liftoff/releases/tag/v1.0.0) includes the finished video and credits. The original 3D models stay private.

## Build

Install the Xcode Command Line Tools and save the wallpaper to Downloads. You can also substitute any local MP4 that plays in QuickTime.

```bash
git clone https://github.com/Athyuth/matrix-liftoff.git
cd matrix-liftoff
./build.sh "$HOME/Downloads/Avengers-4K.mp4"
open build/MatrixLiftoff.app
```

The script copies your video into the app and signs it locally. The original file can then move. To change the video, quit the player, move the previous app out of the build directory, and rebuild.

**Launch at login** — Move the built app to Applications and add it to Open at Login in System Settings. Keep one copy installed.

## Controls

Click the airplane in the menu bar to see the current playback status.

| Menu item | Action |
| --- | --- |
| Pause While Using Other Apps | Enabled by default. Plays only while Finder is frontmost and the desktop is visible. |
| Pause Flight / Resume Flight | Manually hold or resume playback. The automatic checks still apply. |
| Quit Matrix Liftoff | Close the wallpaper layer and reveal your normal desktop. |

## Performance

The player pauses instead of reducing video quality. It checks visibility and load about every three seconds and listens for macOS session and thermal events.

| Trigger | Resume condition |
| --- | --- |
| Display sleeps, screen locks, or session becomes inactive | The active session is visible again |
| Windows cover about 92% of the main display | Coverage drops below 86% |
| CPU reaches 80% or GPU reaches 85% for two samples | Both drop below 65% for three samples and the 20-second hold expires |
| Thermal state reaches fair or higher | The Mac returns to nominal and the cooldown expires |

GPU readings depend on available Apple GPU counters. The coverage estimate uses window geometry. No screen images are captured.

## Preparing a clean loop

Use a constant frame rate and match the motion across the cut. Export up to the frame immediately before the first frame repeats. Repeating that frame at both ends can create a visible hesitation. AVPlayerLooper queues the next pass automatically.
