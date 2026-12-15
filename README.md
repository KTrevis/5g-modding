# 5g-modding

This repository contains [Eidos](eidos/README.md), [Aletheia](aletheia/README.md)
and the [Lua mods](mods/). Each Git worktree has its own sources, mods and
launcher. Create a branch with `git worktree add -b my-feature ../my-feature main`.
No submodule initialization is needed.

## Run locally

Run `./play` from the repository root on macOS. It loads the directories in
`mods/` and uses a disposable copy of the demo save. Use `GAME`, `SAVE` and
`DATA` to override the local executable, save file and extracted data paths.
A worktree needs its own build or an explicit `GAME` path. The default save
comes from the main checkout's `eidos/build-play/profile/saves/pokeblack.sav`.

Run build and SDK commands from `eidos/`. See the [Lua guide](eidos/engine/lua_ui/README.md).
Keep ROMs, extracted data, saves, local tools and build directories out of Git.

## Source history

Eidos history is retained in Git. The Aletheia sources were imported from
the locally available revision `1e6de9cc409368e8d263aa623411f0e3fd37126a`.
Both projects retain their own licenses in [eidos/LICENSE](eidos/LICENSE)
and [aletheia/LICENSE](aletheia/LICENSE).

## Automate mod development

Use `./play` for a visible development session, `./play --no-dev` to disable
agent access, or `./eidosctl start` for a hidden session. List games across
worktrees with `./eidosctl sessions`. See the [CLI guide](eidos/docs/dev-cli.md)
and the [extend-eidosctl skill](.agents/skills/extend-eidosctl/SKILL.md).
