# Wiblood

A small scrolling window manager for macOS 15 or later on Apple silicon, in the style of [niri](https://github.com/YaLTeR/niri). It is written in [Blood](https://blood-lang.org), with no other code and no dependencies. Windows stand side by side in columns, on a strip that can be wider than the screen. The strip scrolls only as far as it must to show the focused column.

## Shortcuts

| Keys | Action |
|---|---|
| Option + arrows | Focus the window on that side |
| Option + Shift + Up/Down | Move the window in its column |
| Option + Shift + Left/Right | Put the window into the next column, or take it out into its own |
| Control + Option + Shift + Left/Right | Move the column |
| Option + Period / Comma | Next or previous width: 1/3, 1/2, 2/3 |
| Option + Minus / Equal | 5% narrower or wider |
| Option + Return | The window covers the screen, and back |
| Option + Shift + F | The column gets the full width, and back |
| Control + Option + F | The column fills the free width next to the others |
| Option + Shift + Minus / Equal | The window gets shorter or taller |
| Control + Option + R | Equal heights in the column |
| Option + Shift + B | Equal columns and heights in the workspace |
| Option + 1 to 9 | Show a workspace |
| Option + Shift + 1 to 9 | Send the window to a workspace |

A lone window fills the screen. Dialogs and windows that cannot be resized float.

## Build and install

Install [Blood](https://github.com/anomalyco/blood) 0.0.23 first. Then:

```sh
./build.sh --install
```

This builds Wiblood, copies it to `/Applications` and starts it. To build and not install, run `./build.sh`.

Wiblood needs the Accessibility permission to see and move the windows of other apps. macOS asks for it at the first start.

The first build makes a signing certificate for this Mac in `~/Library/Application Support/Wiblood`, and all later builds use it, so the permission stays. Keep that folder, and do not share it: a program signed with it can use Wiblood's permission. To sign with your own identity, set `SIGN_ID`.

## Good to know

- Wiblood arranges the main display and the macOS Space that was on screen when it started. On other Spaces and in full-screen apps it waits.
- macOS keeps one point of every window on screen. Hidden windows wait at the bottom corner, where a line 32 points high shows.
- It does not run next to OmniWM, AeroSpace or Amethyst. If one of them opens, Wiblood brings its windows back and pauses.
- Quitting brings every window back on screen. After a crash or Force Quit, Wiblood opens again with the same layout. To stop it, choose Quit in its menu.
- The layout is saved in `~/Library/Application Support/Wiblood/layout.txt`.

## The code

`layout.blood`, `keys.blood` and `saved.blood` hold the rules and call no macOS functions; `blood test` tests them. `worker.blood` talks to other apps, each on its own queue. `track.blood` follows windows and the focus, `motion.blood` moves windows and draws the border, `guard.blood` handles crashes, and `main.blood` holds the callbacks.

The scripts in `probe/` run Wiblood on test windows only: `live.sh`, `sizes.sh`, `tabs.sh`, `safety.sh` and `soak.sh`. `bench.sh` measures processor time, memory and frames. Their helper programs are in Swift. Quit OmniWM and Wiblood first.

Wiblood uses four private macOS functions: one matches a window to its number, and three tell which Space is on screen. It needs no change to System Integrity Protection.

## License

[MIT](LICENSE)
