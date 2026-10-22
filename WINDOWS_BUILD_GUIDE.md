# Building the xnu kernel from Windows (GitHub Actions)

The kernel builds on GitHub's macOS runner, so Windows only needs Git and a browser.
This copy of the workflow has the automatic "build on push" trigger removed, so nothing
builds until you start it by hand.

## Cost warning
- **Public repo:** macOS runner minutes are free.
- **Private repo:** macOS minutes count 10x against your monthly free allowance
  (2,000 minutes on a free account = about 200 macOS minutes). The workflow has a 120-minute
  timeout, so one run can use up to 1,200 allowance minutes. Check Settings > Billing first.
  If in doubt, make the repo public for the build. It contains no personal data
  (do NOT commit your boot.img, backups, or the device tree dumps).

## Steps
1. Install Git for Windows (https://git-scm.com/download/win).
2. On github.com click New repository, name it (for example `ios-joyeuse`), choose Public or Private,
   do NOT add a README or license, and create it.
3. Easiest: unzip this package and double-click `push_to_github.bat`. It asks for your repo URL and pushes everything.
   Manual alternative: in the unzipped `ios-miatoll` folder, right-click > Open in Terminal, then:

       git init -b main
       git add .
       git commit -m "initial"
       git remote add origin https://github.com/YOUR_USER/ios-joyeuse.git
       git push -u origin main

   (Sign in when asked. If a password is rejected, use a Personal Access Token instead.)
4. On GitHub open the repo > Actions tab > "xnu" > Run workflow. Keep the defaults
   (macos_version 13.5, DEVELOPMENT, SWEET, keep_going true) > Run workflow.
5. Wait for it to finish (up to 2 hours). Open the finished run and download the
   artifact named `xnu-kernel` (a zip). If the run fails, open the log and send me the first error lines.
6. Unzip `xnu-kernel` into `xnu/out/` on your Linux machine (the file you need is `kernel.development.sweet`).
   Then continue with JOYEUSE_FIRST_BOOT.md.

Note: the machine config is still called SWEET. That is only a name and is intentional for the first test.
