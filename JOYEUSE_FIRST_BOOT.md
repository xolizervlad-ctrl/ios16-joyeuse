# Joyeuse boot and touch bring-up (Redmi Note 9 Pro Global)

The original Joyeuse baseline test below checks kernel boot only; it does not
test touch or buttons. The user reports that the Sweet-based port now reaches
the lock screen on Joyeuse, but touch is not working. Nothing in these steps
flashes a boot partition (`fastboot boot` runs from RAM). Use the repo README
for the general commands; this file lists Joyeuse-specific details.

## Why the original boot baseline worked
Checked against your phone's live device tree: GIC (0x17a00000 / 0x17a60000), CPU MPIDRs
(0x000 to 0x700), UFS (0x1d84000), framebuffer (0x9c000000, 1080x2400) and the upper RAM bank
(0x100000000) all match what the repo hardcodes. The shim is position independent and has no
device check. The initial kernel-only test therefore used the repo unmodified.

## What differs from the README

1. **Use your own boot.img.** build.sh packs the shim with `--dtb ../dtb/boot_unpacked/dtb`,
   the DTB from the phone's own boot image. Pull it from your phone (cmd.exe, not PowerShell):

       adb root
       cmd /c "adb exec-out dd if=/dev/block/by-name/boot bs=4M > boot.img"

   Then on Linux: `python3 tools/unpack_bootv2.py boot.img dtb/boot_unpacked`
   and send me `dtb/boot_unpacked/header.txt`. build.sh hardcodes sweet's offsets
   (kernel 0x8000, ramdisk 0x1000000, dtb 0x1f00000, tags 0x100, page 4096, header v2).
   If joyeuse's header differs, we change build.sh to match before building.
   (The unpack tool only supports boot header v0 to v2.)

2. **Skip step 2 of the README (iOS root image) for now,** and skip `fastboot flash userdata`.
   You still need the iPhone X device tree (`d22ap.adt`) that mkadt.py reads: README step 2, last part.

3. **Boot args for the first test** (replace the README cmdline in the mkpayload step):

       debug=0xc serial=3 cpus=1 keepsyms=1 -noprogress rd=ufsroot0 sweettouch=0 joyeusetouch=1 sweetkeys=0 wdt=-1

   `sweetfb_noconsole=1` is removed on purpose, so the console text is visible. `cpus=1` is the safe fallback.

4. **Linux is required** for the shim and ADT steps (aarch64-linux-gnu-gcc, mkbootimg, python3, cpio).
   A live USB or VM is fine for this test. The kernel itself builds on GitHub's macOS runner
   (Actions tab > xnu > Run workflow, defaults), then download the `xnu-kernel` artifact.

## Joyeuse touch path

The opt-in driver is in `xnu/patches/0082-sweet-joyeuse-focaltech-geni-spi.patch`.
The port uses the iPhone X device tree for Apple platform identity; it does not
describe Joyeuse's touch hardware. The touch path uses Joyeuse details from the
phone dump and the SM6250 Linux device tree. Add `joyeusetouch=1` to the
known-good Joyeuse boot arguments to select FocalTech over GENI SPI. The
default remains Sweet's Goodix/I2C path. Keep `sweettouch=0` to suppress the
Goodix path while enabling Joyeuse with `joyeusetouch=1`.

The XNU build log confirms patch 0082 applied and `joyeuse_touch.o` compiled.
The first device log had `sweettouch=0` but omitted `joyeusetouch=1`, so the
Joyeuse driver did not start. On the next test, confirm the boot args contain
`joyeusetouch=1` and the log includes `JOYEUSE TOUCH: starting in ...`; then
inspect SPI/frame errors if touch still does not work. The manual GENI/GCC
clock setup and L18A voltage vote remain hardware-unverified.

## Run it
    fastboot boot shim/out/shim-boot.img

Expected: text on screen, then a stop or panic when it cannot mount a root. That counts as success
for this milestone. Hold Power + Volume Down to get back to fastboot.

## Notes
- The kernel keeps a 4 MiB log ring at the end of `userdata`. That can damage LineageOS's data
  partition. If LineageOS then fails to boot, format data in recovery.
- Only `fastboot boot` is used. Do not flash anything else.
- Send me a photo of the screen, or the log (tools/sweet-log-pull.sh from a recovery), if it does not get that far.
