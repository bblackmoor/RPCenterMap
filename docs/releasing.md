# Versioning and releases

RP Center Map follows the commit-count convention used by RP Emote Menu and RP Simple Nameplates. The version series is 0.1; the third component normally equals the number of commits reachable from the new commit.

## One-time setup

Use a full Git clone and Python 3. Enable the tracked hook in each clone:

```sh
git config --local core.hooksPath .githooks
git config --get core.hooksPath
```

## Ordinary commits

Edit, stage, and commit normally. The pre-commit hook updates the TOC version, generates a changelog entry, stages both files, and validates matching metadata. It protects tagged notes and rejects unstaged metadata changes. To supply custom notes, stage a first changelog heading such as `## Unreleased — Improved centering` followed by its notes.

An explicitly staged matching numeric TOC version and changelog entry can override the derived number. Avoid rewriting published history. GitHub web and API commits do not run local hooks.

Manual preparation and validation:

```sh
python scripts/validate_release.py --prepare-staged
python scripts/validate_release.py --staged
```

## Release checklist

1. Commit normally and validate metadata with `python scripts/validate_release.py`.
2. Perform the live checks in [developer documentation](README.md).
3. Copy the inner RPCenterMap folder into the Retail AddOns directory and verify its TOC version.
4. Push the tested commit. If publishing a release, use an annotated tag matching the TOC version (for example, v0.1.4).
5. Package the inner addon folder with its TOC and Lua file. Include the project license when distributing it.

There is currently no automated GitHub release or CurseForge publishing workflow. The validator can check a supplied ZIP with `--archive`; it does not create a ZIP. Do not move existing release tags.
