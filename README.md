# RaidCooldowns-WOTLK

Raid cooldown coordination, assignments and optional encounter/Visual modules.

**Original World of Warcraft 3.3.5a · build 12340 · Interface 30300 · Lua 5.1.**
Current version: **0.1.6-RC2** (prerelease).

<!-- installer-download:start -->
**Download the installable ZIP:** [RaidCooldowns-WOTLK-0.1.6-RC2.zip](https://github.com/mortoize/RaidCooldowns-WOTLK/releases/download/v0.1.6-RC2/RaidCooldowns-WOTLK-0.1.6-RC2.zip)

[Release notes and SHA256 checksums](https://github.com/mortoize/RaidCooldowns-WOTLK/releases/tag/v0.1.6-RC2). This is an RC/beta prerelease. The ZIP is a permanent release asset and downloads without an account. GitHub's `releases/latest` shortcut excludes prereleases; use the links above. The automatic **Source code (zip)** download is the development source, not the installer.
<!-- installer-download:end -->

## Install and update

Download the installer ZIP from [Releases](https://github.com/mortoize/RaidCooldowns-WOTLK/releases). Extract its addon folders directly into `Interface/AddOns`. Keep existing WTF/SavedVariables. Close WoW completely before replacing files and restart afterward.
The automatic GitHub source archive is a development checkout; it is not the installer.

Required dependencies: ElvUI, DBM-Core.
Install the matching WotLK versions of dependencies separately. Optional integrations are documented in the actual TOCs; they are not all mandatory.

Installer folders: `Mortoizes_RaidCooldowns`, `Mortoizes_RaidCooldowns_AQ20`, `Mortoizes_RaidCooldowns_AQ40`, `Mortoizes_RaidCooldowns_AhnKahet`, `Mortoizes_RaidCooldowns_AzjolNerub`, `Mortoizes_RaidCooldowns_BWL`, `Mortoizes_RaidCooldowns_BlackTemple`, `Mortoizes_RaidCooldowns_DrakTharon`, `Mortoizes_RaidCooldowns_EOE`, `Mortoizes_RaidCooldowns_ForgeofSouls`, `Mortoizes_RaidCooldowns_Gruul`, `Mortoizes_RaidCooldowns_Gundrak`, `Mortoizes_RaidCooldowns_HallsOfLightning`, `Mortoizes_RaidCooldowns_HallsOfReflection`, `Mortoizes_RaidCooldowns_HallsOfStone`, `Mortoizes_RaidCooldowns_Hyjal`, `Mortoizes_RaidCooldowns_ICC`, `Mortoizes_RaidCooldowns_Karazhan`, `Mortoizes_RaidCooldowns_MC`, `Mortoizes_RaidCooldowns_Magtheridon`, `Mortoizes_RaidCooldowns_NAXX`, `Mortoizes_RaidCooldowns_ONY`, `Mortoizes_RaidCooldowns_OS`, `Mortoizes_RaidCooldowns_OldStratholme`, `Mortoizes_RaidCooldowns_PitofSaron`, `Mortoizes_RaidCooldowns_RS`, `Mortoizes_RaidCooldowns_Serpentshrine`, `Mortoizes_RaidCooldowns_Sunwell`, `Mortoizes_RaidCooldowns_TOC`, `Mortoizes_RaidCooldowns_TheEye`, `Mortoizes_RaidCooldowns_TheNexus`, `Mortoizes_RaidCooldowns_TheOculus`, `Mortoizes_RaidCooldowns_TrialoftheChampion`, `Mortoizes_RaidCooldowns_ULDUAR`, `Mortoizes_RaidCooldowns_UtgardeKeep`, `Mortoizes_RaidCooldowns_UtgardePinnacle`, `Mortoizes_RaidCooldowns_VOA`, `Mortoizes_RaidCooldowns_VioletHold`, `Mortoizes_RaidCooldowns_Visual`, `Mortoizes_RaidCooldowns_ZG`, `Mortoizes_RaidCooldowns_ZulAman`.

## Source and validation

Runtime sources: `Source/`. Portable test/build helpers: `Development/`.
See [TESTING.md](TESTING.md), [CONTRIBUTING.md](CONTRIBUTING.md), [CHANGELOG.md](CHANGELOG.md) and [the Hungarian guide](docs/README.hu.md).
CI validates original Lua 5.1, the explicit TOC/XML/asset manifest and selected behavioral regressions. Native rendering, combat/taint and FPS/raid acceptance are reported separately.

## License and credits

Original Mortoize code and publication tooling use MIT. Inherited code, data, fonts, media and bundled libraries retain their own notices and terms. See [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). This is not a blanket relicensing of third-party components.

Report reproducible issues without posting account data or complete private saved variables. See [SUPPORT.md](SUPPORT.md).
