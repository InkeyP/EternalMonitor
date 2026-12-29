# EternalMonitor for iPadOS 16.6

This community branch targets the iPad Pro M2 on iPadOS 16.6. It is based on [EternalMonitor v0.4.0](https://github.com/sidebandstudio/EternalMonitor/releases/tag/v0.4.0). Use the Windows 0.4.0 host from the same release. No changes to the host, wire format, or pairing are required.

## Connect over Wi-Fi

1. Put the PC and iPad on the same LAN. Ethernet on the PC works with Wi-Fi on the iPad. Avoid guest networks with client isolation.
2. Open EternalMonitor on Windows. On the iPad choose **Find my computer** and allow local network access. Select the PC, then enter its six-digit pairing code. You can also scan the PC's QR code.
3. If discovery fails, choose **It isn't here → Type an address**. On the PC look under **Settings → Advanced → Network → Address** for the IPv4 address. Check the iPad's Local Network permission and the Windows app's permission on your private network. No port forwarding is needed.
4. For a pen display, select **Mirror** or **Second screen** and turn on **iPad settings → Drawing mode** on Windows. For a pen tablet without a video stream, enable **Touch controls this PC** and select **Graphics tablet → Apple Pencil**. In Krita use Windows Ink. In Clip Studio Paint use Tablet PC.

## Build

The [Actions runs](https://github.com/InkeyP/EternalMonitor/actions/workflows/ipados16.yml?query=branch%3AipadOS-16.6) produce an unsigned arm64 IPA and SHA256SUMS.txt. The IPA needs an installation method that supports locally built apps. A normal App Store install is unavailable for this fork. The application uses the upstream bundle ID, so avoid overwriting a copy with settings you want to keep.

On a Mac with Xcode, run `bash scripts/build-ipados16.sh` at the repository root. The script uses a checksum-verified XcodeGen release if no local version is available and writes the result to `build/ipados16/`. For Codemagic or Bitrise, select a macOS stack with Xcode 16.4 or 26.x, this branch, and the **ipad-16** workflow in the repository configuration. Bitrise collects the files from its artifact directory. There is no store upload or automatic release.

## Device checks

Simulator checks cover discovery, pairing, UDP, input and reconnection using test hosts. On a physical device verify discovery and manual pairing separately, then draw light and heavy strokes, rest a palm on the screen, hover over the corners, rotate the iPad, and reconnect after switching apps. Compare graphics tablet and drawing mode separately. A virtual iPad cannot measure Pencil latency or the quality of a real Wi-Fi network.
