# 04 – Mac machine setup (one time per Mac)

Checklist to make a Mac (M1–M5) able to run the suite from Jenkins or by hand. M5 has all of this (Nov 2026).

## 1. Checklist

| # | Item | How to check | How to fix |
|---|---|---|---|
| 1 | Jenkins agent online | Jenkins → Nodes → `CCID_SIM_Mx` | Start the agent (LaunchAgent or Terminal); M5: `launchctl kickstart -k gui/$(id -u)/com.crestron.jenkins-m5-agent` |
| 2 | Build share not left mounted | `mount | grep OmniMount` | `umount ~/OmniMount` (or `diskutil unmount force ~/OmniMount`) |
| 3 | ChromeDriver 110 | `/usr/local/bin/chromedriver --version` → 110.x | §2 below / `../Mac_Chromedriver_Setup.md` |
| 4 | Python env | `<venv>/bin/python -c "import robot,selenium,SeleniumLibrary; print(robot.__version__)"` | M5: `/Users/admin/Downloads/CCIDE/.venv-rf6` (Py 3.11, RF 6.0.1, Selenium 4.9.1, SeleniumLibrary 6.2.0). Old jobs: `~/Downloads/CCIDE_SIMPL/.venv` |
| 5 | Passwordless install permission | `sudo -k; sudo -n /usr/sbin/installer -pkg ~/omni_builds/drop-mac/.permission-check.pkg -target /` → "installer: Error" = OK, "a password is required" = missing | §3 (narrow rule, M5) – old jobs used a broad NOPASSWD rule |
| 6 | Construct installed for the real user | `ls -ld "/Library/Application Support/crestron-construct/AppStorage"` owner = user | `sudo chown -R <user> ".../AppStorage"` |
| 7 | App flags | `grep ShowApplicationMenu .../Resources/bin/appsettings.json` → "true"; `grep IsHeadlessRunEnabled .../bin/wwwroot/appsettings.json` → true | Setup job step 8 or edit by hand |
| 8 | Empty Solutions folder before runs | `ls ~/Documents/Crestron/Solutions` | `rm -rf ~/Documents/Crestron/Solutions/*` (M5 job does it) |
| 9 | macOS permissions | First manual launch asks to access Documents → **Allow** (unsigned app) | Full Disk Access was not needed |
| 10 | Accessibility (for mac_compat Cmd shortcuts via osascript) | Warning "osascript could not send …" in logs | System Settings → Privacy → Accessibility → allow the agent's Java/Terminal. Without it mac_compat falls back (safe) |
| 11 | One network only for long runs | `ipconfig getifaddr en0` (Wi-Fi) and `en7` (LAN) | Turn Wi-Fi off; an IP switch drops the Jenkins agent |
| 12 | Subversion CLI (only for manual checkouts) | `svn --version` | `brew install subversion`; first `svn info --username <user> <url>` saves the password |
| 13 | Disk space | `df -h ~` | drop-mac can grow to ~9 GB; full results ~0.5–5 GB per run |

## 2. ChromeDriver 110

- Construct embeds Chrome **110.0.5481.192** → driver major must be **110**.
- Code checks `/usr/local/bin/chromedriver` first (then `/opt/homebrew/bin`, `path.yaml`, PATH).
- M5 installed 27 Nov from the official zip (identical bytes to the old repo copy):
  ```sh
  cd /tmp
  curl -LO https://chromedriver.storage.googleapis.com/110.0.5481.77/chromedriver_mac_arm64.zip   # Intel: chromedriver_mac64.zip
  unzip -o chromedriver_mac_arm64.zip
  sudo install -m 755 chromedriver /usr/local/bin/chromedriver
  sudo xattr -d com.apple.quarantine /usr/local/bin/chromedriver
  /usr/local/bin/chromedriver --version
  ```
- Redo only when Construct moves to a new Chrome major. Check Construct's Chrome:
  `strings "/Applications/Crestron Construct.app/Contents/Frameworks/Electron Framework.framework/Electron Framework" | grep -m1 -oE 'Chrome/[0-9.]+'`
- History: an auto-selected ChromeDriver 155 broke the attach in Oct (see `../MAC_LAUNCH_AND_SILENT_INSTALLATION_FIXES.md` §4). The SVN `path.yaml` value `/Users/admin/Desktop/DesktopAutomationCCIDE/Drivers/chromedriver 2` does not exist on M5 – harmless now.

## 3. Install permission rule (sudoers)

File: `mac-setup/ccide-construct-install` (copy of what is installed on M5 at `/etc/sudoers.d/ccide-construct-install`).

It allows user `admin` without password **only**:
- `installer -pkg /Users/admin/omni_builds/drop-mac/* -target /`
- `rm -rf /Applications/Crestron Construct.app` and `/Library/Application Support/crestron-construct`
- `chown -R admin /Library/Application Support/crestron-construct/AppStorage`
- `tee` the two `appsettings.json` files
- and keeps `USER LOGNAME` for the installer (`Defaults!CONSTRUCT_PKG env_keep += "USER LOGNAME"`).

Install (admin, Terminal):
```sh
sudo cp ccide-construct-install /etc/sudoers.d/ccide-construct-install
sudo chown root:wheel /etc/sudoers.d/ccide-construct-install
sudo chmod 440 /etc/sudoers.d/ccide-construct-install
sudo visudo -c          # must print: ccide-construct-install: parsed OK
```
If the Mac user is not `admin`, change `admin` in the file (paths too).
Old helper rule `/etc/sudoers.d/ccide-m5-deploy` and `/Library/PrivilegedHelperTools/ccide-m5-deploy/` can be removed once the new jobs are trusted.

## 4. Why the installer user matters (root-owned AppStorage)

- Construct `.pkg` post-install scripts give their data folders to `$USER`.
- Under `sudo`, `USER=root` → `/Library/Application Support/crestron-construct/AppStorage` (and in Oct: `/Users/root/Documents/Crestron/Crestron Construct/Themes`) become root-owned.
- Result: Construct cannot extract/add modules → tests fail ("Access … is denied", module "(cm)" not added).
- Vendor scripts end with `exit 0` even when they fail → installer success does not prove a good install.
- Seen on M5 17 Nov (run #27/#7: 3 of 4 smoke tests failed); M2 Oct (43 module failures).
- Fix (M5 job): `export USER=$(id -un) LOGNAME=$(id -un)` + sudoers env_keep + `chown -R admin AppStorage` + verify.

## 5. Manual install (no Jenkins)

1. Close Construct.
2. Double-click the 3 `.pkg` files as the normal user (apphost, programming, ui).
3. Set the 2 flags (§1 #7).
4. Check AppStorage owner (§1 #6).
5. First launch by hand once: allow Documents access, accept EULA.
