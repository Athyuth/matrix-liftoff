<div align="center">

# Matrix Liftoff

**A 4K Avengers live wallpaper for macOS that pauses while you work.**

[![Four frames from the wallpaper showing Iron Man, Spider-Man landing, Captain America with his shield, and Thor raising Mjölnir](docs/avengers.jpg)](https://github.com/Athyuth/matrix-liftoff/releases/tag/v1.0.0)

### [↓ Download the 4K wallpaper](https://github.com/Athyuth/matrix-liftoff/releases/download/v1.0.0/Avengers-4K.mp4)

**3840 × 2160** &nbsp; · &nbsp; **48 fps** &nbsp; · &nbsp; **51.25 seconds** &nbsp; · &nbsp; **316 MB**

[Set up on Mac](#build) &nbsp; · &nbsp; [Playback controls](#playback-controls) &nbsp; · &nbsp; [Release notes](https://github.com/Athyuth/matrix-liftoff/releases/tag/v1.0.0)

</div>

---

Iron Man launches through falling code. Spider-Man lands, turns, and swings away. Captain America dissolves into the rain as Thor calls down lightning. The last flash fades back into the opening rain.

Matrix Liftoff plays the loop behind your desktop icons on your main display. Switch to another app and playback pauses. Return to Finder and the video picks up where you left off.

## Build

**You’ll need macOS 13 or later and the Xcode Command Line Tools.** The download above is the video. These commands build the menu bar player on your Mac.

1. Save **Avengers-4K.mp4** in your Downloads folder.
2. Open Terminal and run the following commands.

```bash
git clone https://github.com/Athyuth/matrix-liftoff.git
cd matrix-liftoff
./build.sh "$HOME/Downloads/Avengers-4K.mp4"
open build/MatrixLiftoff.app
```

3. Click the **airplane** in the menu bar to check playback. Switch to Finder to see the wallpaper move.

> **Start at login**
> Move the built app to Applications, then add it to **Open at Login** in System Settings.

## Playback controls

| Airplane menu | What it does |
| --- | --- |
| **Pause While Using Other Apps** | Keeps playback on the desktop by default. Turn it off to keep the wallpaper moving behind other apps. |
| **Pause Flight** / **Resume Flight** | Pauses manually or returns control to the automatic checks. |
| **Quit Matrix Liftoff** | Reveals your usual desktop background. |

## Performance

The native AVFoundation player keeps the video at its original resolution and frame rate. It pauses when the screen locks, the desktop is covered, or the Mac needs to cool down. The wallpaper fills the main display, so the edges may crop on some screens.

<details>
<summary><strong>When does playback pause and resume?</strong></summary>

The app samples load about every three seconds and listens for system events.

| Trigger | Resume condition |
| --- | --- |
| Display sleeps, screen locks, or session becomes inactive | The active session is visible again |
| Windows cover about 92% of the main display | Coverage drops below 86% |
| CPU reaches 80% or GPU reaches 85% for two samples | Both drop below 65% for three samples and the 20-second hold expires |
| Thermal state reaches fair or higher | The Mac returns to nominal and the cooldown expires |

GPU readings depend on available Apple GPU counters. The coverage estimate uses window geometry. No screen images are captured.

</details>

<details>
<summary><strong>Can I use my own video?</strong></summary>

Yes. Replace the MP4 path in the build command with a local video that plays in QuickTime. The script copies the file into the app and signs the build locally. To rebuild, quit the player and move the previous app out of the build folder first.

For a smooth loop, export at a constant frame rate and end one frame before the opening frame repeats. AVPlayerLooper queues the next pass automatically.

</details>

---

**Credits** · Noncommercial fan project. The [Iron Man model by Grant Riley](https://sketchfab.com/3d-models/iron-man-69dde1ad49e94852984e3d83928efd65) was rigged, animated, and rendered with particle effects under [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/). The preview uses frames from the finished video. Original models and rigs are excluded.
