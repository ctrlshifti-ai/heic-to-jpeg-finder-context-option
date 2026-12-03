# HEIC to JPEG — Finder Quick Action

Right-click HEIC photos in Finder and choose **Convert to JPEG**. A JPEG copy appears in the same
folder instantly, and the original photo is left untouched.

**Latest release: [v1.0.0](https://github.com/ctrlshifti-ai/heic-to-jpeg-finder-context-option/releases/tag/v1.0.0)**

| | Download |
|---|---|
| Install | [**Convert-to-JPEG-1.0.0.pkg**](https://github.com/ctrlshifti-ai/heic-to-jpeg-finder-context-option/releases/download/v1.0.0/Convert-to-JPEG-1.0.0.pkg) |
| Uninstall | [**Uninstall-Convert-to-JPEG.pkg**](https://github.com/ctrlshifti-ai/heic-to-jpeg-finder-context-option/releases/latest/download/Uninstall-Convert-to-JPEG.pkg) |

## Compatibility

- Any Mac: **Intel or Apple Silicon** (M1 and later). Runs natively, with no Rosetta needed.
- **macOS 10.15 Catalina or later** (tested on macOS 26).
- Nothing else to install. It only uses tools built into macOS.

## Install

1. Download **[Convert-to-JPEG-1.0.0.pkg](https://github.com/ctrlshifti-ai/heic-to-jpeg-finder-context-option/releases/download/v1.0.0/Convert-to-JPEG-1.0.0.pkg)**.
2. Double-click it in your Downloads folder.
3. Click **Continue → Install**. No admin password is needed.
4. Click **Close** when it says it's installed.

### "Not Opened" warning?

The first time you double-click the package, macOS will probably show a warning that it
"could not verify" it. This is because the package isn't signed with a paid Apple Developer ID.
The warning only has two buttons: **Move to Bin** (or **Move to Trash**) and **Done**.

1. Click **Done**. **Don't** click Move to Bin, which deletes the download.
2. Open **System Settings** yourself (Apple menu → **System Settings**) and click
   **Privacy & Security** in the sidebar. The warning has no button that takes you there.
3. Scroll down to the **Security** section. You'll see a message about
   **Convert-to-JPEG-1.0.0.pkg**. Click **Open Anyway** next to it.
4. Confirm with your password or Touch ID if asked, then click **Open Anyway** again.
5. The installer opens. Continue from step 3 of Install above.

The **Open Anyway** button only shows for about an hour after the warning. If it's gone,
double-click the package again to bring it back. You only need to do this once per package.

## Use

1. In Finder, select one or more `.heic` photos.
2. Right-click → **Quick Actions** → **Convert to JPEG**.
3. `photo.heic` becomes `photo.jpg` in the same folder. If `photo.jpg` already exists, it saves
   `photo-1.jpg`, `photo-2.jpg` and so on, and never overwrites anything.

The option only appears when HEIC/HEIF photos are selected.

## Uninstall

1. Download **[Uninstall-Convert-to-JPEG.pkg](https://github.com/ctrlshifti-ai/heic-to-jpeg-finder-context-option/releases/latest/download/Uninstall-Convert-to-JPEG.pkg)**.
2. Double-click it and click **Continue → Install**. "Install" here runs the removal.
3. The menu item is gone. JPEGs you already made are kept.

If the same "Not Opened" warning appears, click **Done**, not Move to Bin, and follow the
[steps above](#not-opened-warning) for **Uninstall-Convert-to-JPEG.pkg**.

**By hand instead:** in Finder choose **Go → Go to Folder**, type `~/Library/Services`, and drag
**Convert to JPEG.workflow** to the Trash.

## Troubleshooting

- **Option not showing:** open **System Settings → General → Login Items & Extensions → Finder**
  (older macOS: **System Settings → Privacy & Security → Extensions → Finder**) and make sure
  **Convert to JPEG** is ticked.
- **Still missing:** close and reopen the Finder window, or log out and back in.
- **Why under "Quick Actions" and not the main menu?** macOS puts all Quick Actions in that
  submenu. A top-level item would need a separate signed Finder extension app.

---

## For developers

### Project layout

| Path | What it is |
|---|---|
| `Convert to JPEG.workflow/` | The Automator Quick Action itself |
| `pkg/install-scripts/postinstall` | Refreshes Finder after the installer copies the workflow |
| `pkg/uninstall-scripts/postinstall` | Deletes the workflow and refreshes Finder |
| `pkg/resources/` | The "done" pages shown at the end of each installer |
| `make-release.sh` | Builds both `.pkg` files |
| `Install.command`, `Uninstall.command` | Install or remove straight from a clone, without packages |

### Install from source

```bash
git clone https://github.com/ctrlshifti-ai/heic-to-jpeg-finder-context-option.git
cd heic-to-jpeg-finder-context-option
./Install.command
```

Run `./Uninstall.command` to remove it.

### Making a release

```bash
./make-release.sh 1.1.0
```

This builds two packages in `dist/`, which git ignores:

- `Convert-to-JPEG-1.1.0.pkg` installs the workflow into the user's `~/Library/Services`, so no
  admin password is needed, then refreshes Finder.
- `Uninstall-Convert-to-JPEG.pkg` contains no files. Its script removes the workflow.

Both packages are marked for Intel and Apple Silicon and require macOS 10.15 or later. Push your
changes, create a GitHub release tagged `v1.1.0` from `main`, and attach both files. Then update
the version in the download links at the top of this README.

### How it works

`Convert to JPEG.workflow` is an Automator Quick Action that runs a short shell script on the
selected files using macOS's built-in `sips` tool:

```bash
sips -s format jpeg -s formatOptions best "photo.heic" --out "photo.jpg"
```

`Contents/Info.plist` limits the menu item to Finder and to HEIC/HEIF files.

## License

MIT. See [LICENSE](LICENSE).
