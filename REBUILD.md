# Rebuild Ninth-Company-Resources

This resource archives procedure uses the [December 28, 2026 snapshot](https://github.com/bdredenbach/Ninth-Company-Resources/tree/e36ce82b4f6e85235663b5533aa3080f2d4b7ae6) of `packs-0.59.8`. The original source commit is `e36ce82b4f6e85235663b5533aa3080f2d4b7ae6`. The recovery branch keeps that commit as its parent. The script checks the committed tree and required files, then exports that exact revision when requested. It ignores local source edits.

## Recover on a new machine

Use a full Git clone, Bash and tar on Linux or WSL. Use a new path for each build. Install the matching tools in the same environment as the shell.

Python 3.10 or newer. The branch contains split archives for core, world and cinematics, plus an updated cinematics tail and a separate delta.

```bash
git clone --branch recovery/rebuild-20261228 https://github.com/bdredenbach/Ninth-Company-Resources.git
cd Ninth-Company-Resources
bash rebuild.sh check
bash rebuild.sh build ../Ninth-Company-Resources-restored
```

The check is read-only. The build creates a new source export and leaves it for inspection, including after a failure. It never replaces an existing directory. A passing source check only establishes Git object integrity and required file presence. Check the actual result of a new build before treating the snapshot as tested.

## Verify the result

The four reconstructed archives are under assembled/. The 0.59.8 cinematics reuse the first two 0.59.5 parts and change the third. The delta is a separate file. The script prints SHA-256 for comparison with an independently trusted catalog. Download the additional bestiary, characters, company, motion and voice packs and catalog from the v0.59.3 GitHub release. Retain the release assets alongside an offline source mirror. A normal Git clone omits release attachments.

## Keep an independent copy

From the full clone, create a new bundle outside the repository and verify it. Store it on an independent protected drive. Git bundles omit untracked files, service data, LFS object content and release attachments. Keep those separately if needed.

```bash
git bundle create ../Ninth-Company-Resources-20261228.bundle --branches --tags --remotes
git bundle verify ../Ninth-Company-Resources-20261228.bundle
```

The recovery revision is fixed. After new work, back up the updated branches and repeat the clean build against a newly reviewed revision.
