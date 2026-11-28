# configuration-chrome

Google Chrome set up like the Firefox config: the same keys, a smaller top bar,
and only three extensions. Chrome keeps its **default fonts** — nothing here
sets a font.

## Install

```bash
./install.sh                                # asks which extensions, and for sudo once (the policy file)
./install.sh --extensions=vimium-c,bitwarden # exactly these (or all / none), no question
./install.sh --dry-run                      # show what it would do
```

The extensions to pick from are in `extensions.conf` (all three ticked by
default). Your answer is kept in `~/.cache/chrome-config/extensions`, and a run
with no terminal (boot) uses it — it never re-adds one you unticked. Unticking
never uninstalls: remove it from the browser's extensions page. From
best-linux-environment's `./setup.sh`, the list is asked there instead, and only
when you tick the browser.

It does not install Chrome. Get it with best-linux-environment:
`./setup.sh only google-chrome`. Safe to re-run; an unchanged file is not touched.

Then **close Chrome and start it again from the menu** (rofi). The menu entry is
what applies the smaller UI.

## What you get

| | How |
|---|---|
| Super+k / Super+j — next / previous tab | Vimium C key map |
| Super+h / Super+l — back / forward | Vimium C key map |
| Super+1 … Super+8 — tab 1..8, Super+9 — last tab | Vimium C key map |
| Ctrl+d — duplicate the tab (instead of "bookmark") | Vimium C key map |
| Smaller top bar: 87px → 73px | `launch.sh` starts Chrome with `--force-device-scale-factor=0.8` |
| Pages keep their normal size | default zoom set to 125% (= 1 / 0.8) |
| Address bar shows the full URL, `https://` included | profile pref |
| No "Restore pages?" bubble after a reboot | profile pref |
| New tab = a blank web page, so the keys work there too | policy |
| Dark Gruvbox colour (`#282828`) | policy |
| No password manager, no autofill, no metrics, no prefetch | policy |
| Chrome never asks to be the default browser | policy |
| Vimium C, Bitwarden, Wappalyzer (+ Keepa, opt-in) — installed and pinned | policy |
| Vimium C's hint/HUD colours, same as Firefox | `vimium-c-settings.json` |

Chrome shows "Managed by your organization" in its menu. That is the policy file
at `/etc/opt/chrome/policies/managed/chrome-config.json`; nobody else manages it.

## The UI scale

`CHROME_UI_SCALE` (default `0.8`) sets how big Chrome's own UI is. To change it
on one machine:

```bash
cp chrome.local.example chrome.local   # git-ignored
# edit CHROME_UI_SCALE, e.g. 0.75 for an even smaller bar
```

Restart Chrome from the menu. The default zoom follows the scale by itself.

## Files

| File | What it is |
|---|---|
| `install.sh` | writes the policy, the menu entry, installs classic-level, applies the profile |
| `launch.sh` | what the menu entry runs: applies the profile if Chrome is closed, then starts it scaled |
| `extensions.conf` | the three extension IDs |
| `vimium-c-settings.json` | Vimium C's key maps and CSS |
| `vimium-c-sync.mjs` | writes that JSON into Chrome's sync storage for Vimium C (a LevelDB) |
| `chrome.local.example` | the per-machine UI scale |

## Where the keys do NOT work

Chrome has no way to add browser-level shortcuts (Firefox has autoconfig, Chrome
has nothing like it). So the keys go through Vimium C, which only runs inside web
pages. They do nothing:

- on `chrome://` pages and the Chrome Web Store
- while the address bar or a Chrome popup has focus — press Esc or click the page

Chrome's own keys work everywhere: Ctrl+PgDn / Ctrl+PgUp for tabs, Ctrl+1..9 to
jump to a tab.

## What Firefox has and Chrome can't

- **Hiding the whole toolbar** (Ctrl+Shift+B in Firefox) — Chrome only hides it in fullscreen (F11).
- **The tab list in the window title** — an extension can't change Chrome's window title.
- **One zoom for all sites** — Chrome always remembers zoom per site.

## When things change

- Profile settings and Vimium C's settings are written only while Chrome is
  closed: Chrome rewrites those files when it exits. `launch.sh` does it at
  every start, `install.sh` when you run it with Chrome closed.
- If Chrome Sync is on, Vimium C's settings also sync from your Google account.
- Vimium C reads its synced settings only on its **first install**, then keeps its own
  copy. So `vimium-c-settings.json` seeds a fresh install; change it later in Vimium C's
  options, or remove and reinstall Vimium C to read the file again.
- The policy removes and blocks the original Vimium: with Vimium C, both would grab every key.
