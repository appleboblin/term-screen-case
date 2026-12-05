# term-screen-case

A 3D-printed retro monitor case for the Corne screen dongle (a Seeed XIAO nRF52840 and a Waveshare 1.69" screen), written in OpenSCAD. The screen's firmware is zmk-term-screen, built from zmk-config.

`README.md` is the guide to printing and building it; keep it and its pictures up to date with the design. `./build.sh` (inside `nix shell nixpkgs#openscad`) writes the STLs in `stl/` and checks that no parts overlap; run it before committing a design change. `viewer/` holds the 3D preview and the script that makes the README pictures.

## Related repos

These repos are cloned next to this one under `~/github`:

- `~/github/zmk-config`: the owner's Corne config, where every firmware is built (`nix develop`, `just build <target>`) and where `config/west.yml` pins each firmware module. Its `docs/dual-mode/` and `docs/term-screen/` hold Corne notes and the term-screen PLAN and SPEC.
- `~/github/zmk-dual-mode`: the dongle/standalone switching module, with its own PLAN and SPEC. zmk-config builds it from a local checkout with `DUAL_MODE_DIR=~/github/zmk-dual-mode`.
- `~/github/zmk-term-screen`: the terminal-style screen on the XIAO dongle, a fork of zmk-dongle-screen (YADS). zmk-config builds it from a local checkout with `TERM_SCREEN_DIR=~/github/zmk-term-screen`.
- `~/github/nice-view-custom`: the nice!view screens on both halves. The GitHub repo is now `appleboblin/nice-view-art`.
- `~/github/notes`: the owner's SilverBullet notes, with pages on this keyboard in `projects/keyboards/`.

## Git workflow

- Never commit or push to `main`. Every change goes through a pull request, on a branch named for it in kebab case.
- Never run force pushes or history rewrites (`reset --hard`, `rebase`, `commit --amend`, `filter-*`), or commands that throw away uncommitted work (`clean -f`, `checkout -f`/`--`, `restore`). Print the exact command for the owner to run and say why it's needed.

## Commit and PR style

Write for someone who hasn't read the code.

- PRs are squash-merged. The PR title and description become the commit message, and GitHub adds "(#N)" to the title, so the owner can merge on GitHub without editing anything.
- PR title: a short, plain summary of what changed.
- PR description: a few short bullets, one per change, saying what changed and why in plain words. No headings, no diff blocks: GitHub already shows the changes.
- Commits on the branch follow the same style: a short summary line and an optional bullet body, then the credit lines below.

## Reviews and merging

- A PR can be reviewed by a different model from the one that wrote it, in Claude Code or OpenCode. The reviewer posts its review as a PR comment (`gh pr comment <N> --body …`) ending with its `Reviewed-by:` line. Fixes the review asks for go in new commits on the same branch, each with the fixer's `Co-Authored-By:` line.
- Merge with a squash. The owner usually merges on GitHub without editing anything. A model that merges, when asked to, may write a better squash message with `gh pr merge <N> --squash --subject … --body …`, for example after many commits: same format as a PR description, ending with every `Co-Authored-By:` line from the branch's commits, because GitHub doesn't add them to a message passed this way.

## Credit lines

Every model that worked on a PR signs it with its own credit line, using its own model name and the address of the tool running it:

| Tool        | Address                 |
| ----------- | ----------------------- |
| Claude Code | `noreply@anthropic.com` |
| OpenCode    | `noreply@opencode.ai`   |

Running in a tool that isn't listed? Ask the owner for its address and add a row here in the same PR.

| You…                                                                   | Your line, at the end of…                        |
| ---------------------------------------------------------------------- | ------------------------------------------------ |
| wrote or changed files in a commit, including fixes a review asked for | that commit: `Co-Authored-By: <model> <address>` |
| posted a comment on a PR: a review, a follow-up, a reply               | that comment: `Reviewed-by: <model> <address>`   |

e.g. `Co-Authored-By: DeepSeek V4.1 Flash 1017 <noreply@opencode.ai>`, `Reviewed-by: Claude Opus 5.5 <noreply@anthropic.com>`. When several models wrote a commit, it ends with one `Co-Authored-By:` line per model. A credit line belongs to the model it names: write and change only your own, and leave other models' lines and comments exactly as they wrote them.

`Reviewed-by:` is how the owner tells which model said what in a PR's conversation, so it lives on comments only. The PR description carries no credit lines at all: it becomes the squash commit's message and ends with its last bullet, and GitHub adds the commits' `Co-Authored-By:` lines when it squashes.

Credit lines are the only sign-off: no "Generated with Claude Code" line and no `Claude-Session:` line.
