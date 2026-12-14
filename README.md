# rex-handoff

Your agent hit its usage limit in the middle of a task. Open the command palette in [Rex](https://www.superlogical.com/rex/), run "Handoff to Another Agent…", and the other agent opens in a new tab, in the same folder, already told what the first one was doing. You paste nothing.

![Rex with Claude Code stopped on its usage limit, and the command palette open on "Handoff to Another Agent…"](handoff.png)

It works both ways, from Claude Code to Codex and from Codex to Claude Code. If you also have Antigravity (`agy`) or Grok installed, they are in the list too.

## What you need

- Rex on macOS 15 or later
- Claude Code (`claude`) and Codex (`codex`), or at least one of them and another agent from the list

## Install

In a Rex tab:

```sh
git clone https://github.com/clementrog/rex-handoff ~/.config/rex/plugins/handoff
printf '\nrequire("plugins.handoff").setup()\n' >> ~/.config/rex/init.lua
rex config reload
```

Run `rex config reload` in a Rex tab: Rex puts its `rex` command on the PATH of its own tabs only.

## Use

On the tab where the agent stopped, press ⇧⌘P, type "handoff" and pick who takes over. The other agent is first in the list, so Enter is enough. With only one agent installed, it hands off to it straight away.

The new agent's first message holds the stopped agent's last reply, read off the tab, and where that agent keeps its session files, in case it needs more. It checks the folder's state, then carries on.

With the [pick-up skill](https://github.com/clementrog/skills) installed, Claude Code and Codex use it to find the stopped session and read it whole. The reply is then saved in `~/.cache/rex-handoff`, readable by you only. Each handoff deletes the saved replies older than a week.

## From the command line

```sh
~/.config/rex/plugins/handoff/bin/rex-handoff --help
```

`--print` shows the tab it would open and its first message, and opens nothing.

## Uninstall

Remove the `require("plugins.handoff")` line from `~/.config/rex/init.lua`, then run `rm -rf ~/.config/rex/plugins/handoff ~/.cache/rex-handoff` and `rex config reload`.

## About

Made by [Clément Rog](https://clementrog.com). Not affiliated with Superlogical. MIT license.
