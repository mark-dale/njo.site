# njo.site – notes for Claude

Central home for Mark's public app pages and OTA firmware, published with GitHub Pages from `mark-dale/njo.site` (branch `main`, Jekyll). Live at `https://mark-dale.github.io/njo.site/`. This is the ONLY place the site is edited; app projects (DoStuff, Zuroku, NEVigator, AirSense…) just link here and keep no copies.

## Layout
- `index.md`: list of apps. `_layouts/default.html`, `assets/style.css`: shared look (dark/orange).
- `<app>/index.md` (support), `<app>/privacy.md`, `<app>/icon.png`: one folder per app. Front matter: `title`, `icon`, `home`.
- `<app>/firmware/`: OTA files for apps that have them: `manifest.json` plus versioned `.bin` files (currently `airsense`). The manifest lists EVERY release: `{"releases":[{"version","url","sha256"},…]}`. The device offers all newer versions as upgrades and only the next-older one as a downgrade (rules in `AirSense/PROJECT.md`). For UI testing without binaries, create a dummy set with `tools/dummy-manifest.sh airsense test/<set> <versions…>` (device address: `…/airsense/firmware/test/<set>/`) and delete it afterwards; it is public.
- `tools/new-app.sh <slug> "<Name>"`: scaffolds an app folder and index entry. `tools/release-firmware.sh <project> <firmware.bin> <version>`: copies the binary, rewrites the manifest from all binaries present; refuses if the binary lacks the version string. `tools/dummy-manifest.sh <project> <folder|.> <version>...`: fake manifest without binaries (installing from it 404s by design). `tools/manifest-lib.sh` is shared.

## Working agreements
- Don't commit or push unless Mark says so. Pushing publishes (Pages rebuilds in a minute or two); firmware pushes are public, so never put secrets in an image.
- Adding an app: run `tools/new-app.sh`, fill in the pages, add the support and privacy URLs to the app's own listing docs.
- The manifest is read by a small matcher on the device (`AirSense/src/OtaVersions.h`, `ManifestParser.h`): flat string values only, https URLs, 64-hex sha256, dotted numeric versions. The scripts write it; don't hand-edit. Change the scripts and the device parser together.
- Keep every released binary: users can only step back one release at a time, so each older one must stay downloadable (about 1.1 MB each; git history grows). Delete a binary by hand only if you also accept that its version vanishes from the manifest.
- Release steps for AirSense: set `AIRSENSE_VERSION` in `src/Version.h`, test, `pio run`, run the release script, review the manifest, then commit/push when Mark says so. Try new releases first by pointing a device at a `test/` manifest. Pages can cache for ~10 minutes.
- Local preview (optional): `bundle exec jekyll serve` if Jekyll is installed; otherwise check on the live site after pushing.

## Projects that use this
- DoStuff, NEVigator (`dostuff/`, `nevigator/`), Zuroku (`zuroku/`, to add), AirSense (`airsense/`; manifest URL `https://mark-dale.github.io/njo.site/airsense/firmware/`, the device adds `manifest.json` to a folder address). TumblrPics uses a separate repo (`tumblrpics-oauth`).
