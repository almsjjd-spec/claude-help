# tackintosh

A Mac-looking, Arch-based live USB: KDE Plasma, WhiteSur theme, Inter font,
top bar, centered dock. First version: **live USB only** (boot it and try it;
an installer comes after we confirm it boots).

## Build it (about 30 minutes, nothing to install)

1. **Make the repository Public.** On GitHub open your repo, then
   Settings, scroll to the bottom ("Danger Zone"), Change visibility, Public.
   Free private repos only get 500 MB of build storage and the ISO is
   bigger than that. Nothing secret is in this project.
2. **Upload the files.** In the repo click "Add file", then "Upload files".
   Unzip this project on your computer first, then drag in everything:
   `README.md`, `WORKFLOW-build.yml`, and the `scripts` and `assets` folders.
   Click "Commit changes".
3. **Create the workflow file.** Click "Add file", then "Create new file".
   In the name box type exactly `.github/workflows/build.yml`
   (typing the slashes makes the folders). Open `WORKFLOW-build.yml` from
   this project in Notepad, copy everything, paste it into the big box,
   click "Commit changes".
4. **Run it.** Open the "Actions" tab, click "Build tackintosh ISO" on the
   left, then "Run workflow" (green button), then "Run workflow" again.
5. **Wait** 20 to 40 minutes. A green tick means it worked.
6. **Download.** Click the finished run, scroll to "Artifacts", click
   `tackintosh-iso`. You get a .zip; unzip it to get `tackintosh-....iso`.

If the run turns red, open the run, download the `build-report` artifact
(or copy the red error text) and send it to me.

## Put it on a USB stick

Use a USB stick of 8 GB or more (everything on it will be erased).
On Windows, use Rufus (rufus.ie): pick the .iso, leave defaults, and if it
asks, choose **"Write in DD Image mode"**. Balena Etcher also works.

## Boot it 

Restart and tap the boot-menu key right at power-on (on HP it is usually
**F9**, sometimes Esc then F9) (On Dell usually its f12). Pick the USB stick. In the menu choose
"tackintosh live session". It logs in by itself as "liveuser" (no password).

## Report bugs

Tell me: did it boot, did the desktop appear, what looks wrong (a photo of
the screen is perfect), and whether the screen is smooth or laggy. If the
desktop loads, open Konsole (the black terminal icon in the dock), type
`lspci | grep -i vga` and send me that line.

## Switching to a dark look

In `scripts/prepare.sh` change `VARIANT="light"` to `VARIANT="dark"`
and run the build again.
