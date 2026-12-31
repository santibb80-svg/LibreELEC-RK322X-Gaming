# Gaming stack integration plan — RK322X

Status: **source audit and experimental package stage**. No target package or full image has been built yet. This branch is intentionally separate from `main`.
No image has been built from these changes and no hardware compatibility is claimed.

## Upstream base

- LibreELEC fork: https://github.com/rk-unofficial-cfw/LibreELEC.tv
- Branch: `libreelec-12.2-rk322x`
- Audited commit: `2625dcb2dd16af742c351d1c2d36e32e9e3bcd66`
- Build target: `PROJECT=Rockchip DEVICE=RK322X ARCH=arm UBOOT_SYSTEM=rk322x`

## Verified graphics baseline

Values below come from the package recipes and device options at the pinned upstream commit:

| Layer | Declared baseline |
|---|---|
| Kernel | Linux 6.16.12 |
| Mesa | 25.1.9 |
| libdrm | 2.4.125 |
| Gallium driver | Lima |
| OpenGL ES | GLES 2 enabled for the RK322X project |
| Display stack | DRM/KMS + GBM/EGL (no desktop display server) |
| Target CPU | Cortex-A7, hard-float, NEON-VFPv4 |

Do not confuse package recipe versions with proof of runtime operation on a specific board. The actual generated image and device must be tested.

## Existing upstream functionality

- The RK322X project already builds multiple RK322X device trees, including `rk322x-box-mxq4k_r29.dtb`.
- LibreELEC already has many Libretro core recipes under `packages/emulation/libretro-*/`.
- These recipes build shared Libretro cores; they do **not** provide the standalone RetroArch frontend.
- This upstream branch has no EmulationStation or standalone RetroArch recipe.
- The distro defaults to Kodi. A Kodi-free target is possible in principle through the existing mediacenter abstraction, but the complete dependency closure and boot flow still need to be audited before changing image configuration.

## Reference implementation: rk322x-retrobox

Repository: https://github.com/BenedettiLucca/rk322x-retrobox

Useful findings to adapt, not copy blindly:

1. EmulationStation uses SDL2 and its own GLES2 context on KMS/GBM.
2. RetroArch is built with its native KMS video driver and GLES2; desktop OpenGL, X11, Wayland, Vulkan and SDL2 video are disabled.
3. Its Lima RGB565 workaround is a small patch against RetroArch commit `7872266`. The patch is stored in this branch for review and must be checked against the exact source before use.
4. EmulationStation must release DRM master before RetroArch starts. This fork's `FileData::launchGame()` deinitializes the renderer when `HideWindow=true` and reinitializes it after the emulator exits; the integration seeds that setting.
5. The reference reports an ARMv7 Cortex-A7/Mali-400 system, but its results do not prove performance on every RK322X board.

## Integration work plan

### RetroArch source pin and patch validation

The reference build script pins RetroArch commit `787226644cca71125301c9d2154505720ffe530c`. Although the reference README describes the binary as RetroArch 1.22.2, this commit is **not** the `v1.22.2` tag; the release tag points to `69a4f0ea1e8aaf442ae485f8e2f7b31a1776576`. The Lima patch applies to the pinned commit, so the experimental recipe uses the exact commit rather than silently mixing the patch with the release tag.

- Source archive: `https://github.com/libretro/RetroArch/archive/787226644cca71125301c9d2154505720ffe530c.tar.gz`
- Verified archive SHA256: `faac8d73ad203e1e3c1dacccc3503e90da76e8e5c06127869469dab70cf9516a`
- GitHub Actions patch applicability and configure-option checks: passed (run [52994801012](https://github.com/santibb80-svg/LibreELEC-RK322X-Gaming/actions/runs/52994801012)).
- Experimental package recipe: `packages/emulation/retroarch/package.mk`.
- The recipe selects seven existing LibreELEC cores with redistributable open-source licenses (GPLv2/GPLv3/MPLv2): FCEUmm (NES), Gambatte (GB/GBC), mGBA (GBA), PCSX-ReARMed (PS1), Beetle PCE Fast (PC Engine), BlastEm (Mega Drive/Genesis), and Stella (Atari 2600).
- The core recipes normally populate the build sysroot for Kodi add-ons. RetroArch's install step explicitly copies those shared objects into `/usr/lib/libretro` for standalone use.
- The package has not yet been compiled in the LibreELEC ARM build system.

### SDL2 and EmulationStation source selection

The frontend candidate is the MIT-licensed Batocera EmulationStation fork, pinned to commit `af8667cdcd22f62e54f6144b532b45c0a428ae75`. It is preferable to the RetroPie branch for this LibreELEC base because it uses FFmpeg for video playback and its image path does not require the separate VLC and FreeImage packages. It still needs SDL2_mixer, FFmpeg, FreeType, CURL, RapidJSON, pugixml and ALSA; these are either already packaged by LibreELEC or are added as explicit dependencies below.

- SDL2 `2.30.12`, tag commit `8236e01a9f758d15927624925c6043f84d8a261f`, SHA256 `560da2e54dd8af933e35bd08fb1b6cf80d4f6938c67710fecf13b7e9bdd6c47e`.
- SDL2_mixer `2.8.0`, tag commit `a37e09f85d321a13dfcf0d4432827ee09beeb623`, SHA256 `1146f00815c8ad22c3d48fbe31ae23dc5997936ebf30b4b3aeab6eab7ea1db3e`. Initial recipe keeps WAVE support only and disables optional codec libraries; OGG/MP3 music and sound effects are not enabled yet.
- EmulationStation commit `af8667cdcd22f62e54f6144b532b45c0a428ae75`, SHA256 `971ca2586ce72b01f4d1c84bfc35da8766fb22f69057ec6ed0d6fd7da62e3ef0`.
- Experimental recipes: `packages/graphics/sdl2/package.mk`, `packages/audio/sdl2_mixer/package.mk`, and `packages/emulation/emulationstation/package.mk`.
- The EmulationStation package installs its resource tree, a seven-system `es_systems.cfg`, a first-boot settings seed, and a systemd service for direct KMS startup on tty1. No third-party theme is bundled in this first pass.
- The service stores writable state under `/storage/system` and creates ROM directories under `/storage/roms`. `LoadEmptySystems=true` makes the platform list visible before ROMs are copied.
- `HideWindow=true` is set so EmulationStation deinitializes its renderer before launching RetroArch and reinitializes it when the game exits; this is the source-level DRM/KMS handoff used by this fork.
- The RK322X options patch selects `MEDIACENTER="emulationstation"`, so the virtual mediacenter package is configured to depend on this frontend instead of Kodi. The final image has not yet been built to confirm the resulting package closure.
- `scripts/apply-gaming-stack.sh` overlays the four package directories into the pinned LibreELEC checkout and applies the RK322X mediacenter patch.
- SDL2 is configured for KMSDRM + GBM/EGL + GLES, ALSA and udev; X11, Wayland and desktop OpenGL are disabled.
- EmulationStation is configured for GLES2, system pugixml, no CEC, no Kodi menu, no PulseAudio and no TTS.
- GitHub Actions checks passed: source pins and archive hashes (run [52997011993](https://github.com/santibb80-svg/LibreELEC-RK322X-Gaming/actions/runs/52997011993)); SDL2 KMSDRM/GBM/EGL/GLES configuration, SDL2_mixer configuration, EmulationStation GLES2 configuration, XML validation, patch applicability, and overlay application (run [53000554169](https://github.com/santibb80-svg/LibreELEC-RK322X-Gaming/actions/runs/53000554169)).
- These are Ubuntu host-side CMake configure checks and source/overlay checks. No ARM package has been compiled and no image has been built or boot-tested.

### Stage 1 — source and dependency audit
- [x] Pin and inspect LibreELEC upstream branch.
- [x] Record Mesa, libdrm, kernel and RK322X graphics configuration.
- [x] Confirm Libretro cores exist independently of Kodi.
- [x] Inspect RetroBox KMS/GLES2 build and RGB565 patch.
- [x] Select and pin the Batocera EmulationStation fork and inspect its GLES2/FFmpeg dependency graph.
- [x] Add an experimental SDL2 KMSDRM/GLES2 recipe and validate the upstream source options.
- [x] Add a minimal SDL2_mixer recipe and pin its source archive.
- [x] Add an experimental RetroArch KMS/GLES2 recipe pinned to the patch-compatible commit.
- [x] Validate the Lima patch against the exact pinned source commit.
- [x] Add the EmulationStation systemd boot service, ROM/system configuration and first-boot settings.
- [x] Select EmulationStation as the RK322X mediacenter so Kodi is not part of this target.
- [ ] Audit the complete Kodi-free package dependency closure during the first LibreELEC build.

### Stage 2 — isolated package recipes
- [x] Add an experimental pinned RetroArch KMS/GLES2 recipe and its Lima patch.
- [x] Add experimental SDL2 KMSDRM/GLES2 and SDL2_mixer recipes.
- [x] Add a pinned Batocera EmulationStation GLES2 recipe.
- [ ] Build and validate these packages inside the LibreELEC package environment.
- [x] Select seven Libretro cores and copy their shared objects into `/usr/lib/libretro`, independently of Kodi game add-ons.
- [x] Add a systemd service and configure EmulationStation's renderer deinitialization for DRM-master handoff.
- [ ] Verify the ES-to-RetroArch handoff and recovery on the actual RK322X board.

### Stage 3 — board safety and image
- Review the R29 Device Tree and CPU operating points for the user's RK3228A board.
- Keep conservative CPU limits; do not copy 1.2/1.4 GHz settings from unrelated RK3229 boxes.
- Keep SD-card boot as the only test path. Do not erase or flash internal eMMC.
- Build in GitHub Actions only after the U-Boot source-fetch problem is resolved.
- Test boot, HDMI, Ethernet, SSH, ES, controller input, audio and several cores separately.

## Hardware-specific warning

The user's board is marked R29 and uses RK3228A with 1 GB LPDDR3. A maintainer's report for some R29 boards warns that the CPU power design may not sustain the generic 1.2 GHz operating point. The `mxq4k_r29` DTB is a promising starting point, not proof that the user's exact PCB revision is supported. Never flash an unverified DTB or bootloader to eMMC.

## First-boot and hardware limitations

The initial systems list contains seven platforms but no ROMs or BIOS files. No copyrighted game content is included. ROMs are expected under `/storage/roms/<system>/` and can be transferred over SSH/SFTP. The PS1 core may require a separately supplied BIOS.

The user's TV Box currently has no confirmed keyboard or gamepad attached. EmulationStation may display its first-run input setup until a compatible controller or IR remote is available; this is a hardware usability issue, not a build failure. No TV Box settings or internal eMMC have been changed.

## Build blocker

The last full LibreELEC baseline build stopped while downloading U-Boot 2025.07: the upstream FTP endpoint timed out and LibreELEC's configured mirror returned 404. The proposed alternate mirror has not yet been downloaded and SHA256-verified. No new full build should be launched until that is resolved.

## Scope of this branch

This branch is for reviewable, isolated integration work. `main` remains unchanged. Do not merge this branch or describe it as a working gaming image until CI builds and SD-card hardware tests pass.
