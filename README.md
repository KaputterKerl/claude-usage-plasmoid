# Claude Usage

![Panel screenshot](screenshot.png)

KDE Plasma 6 widget that shows your Claude 5-hour and weekly usage limits as two stacked bars, in the panel or on the desktop.

- Green below 70 %, yellow from 70 %, red from 90 %
- Click the popup for reset times, click the popup body to refresh
- Hides itself when the login token is expired (start Claude Code to refresh it)

## How it works

`package/contents/code/usage.py` reads the OAuth token that Claude Code stores in `~/.claude/.credentials.json` and queries `https://api.anthropic.com/api/oauth/usage`. The token is only read, never refreshed or written, and nothing is sent anywhere else. This endpoint is undocumented and may change.

Requires Claude Code to be logged in (Pro/Max subscription), `python3`, and Plasma 6.

## Install

```
git clone https://github.com/KaputterKerl/claude-usage-plasmoid
cd claude-usage-plasmoid
kpackagetool6 -t Plasma/Applet -i package
```

Then add "Claude Usage" via right-click, Add Widgets. Update with `-u` instead of `-i`.

## License

MIT
