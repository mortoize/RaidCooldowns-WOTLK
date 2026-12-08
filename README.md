## Local 0.1.7-RC7 — guild performance (unpublished)

Native original-client guild membership checks replace detailed roster walks for boolean questions. Shared Whisper library minor3 keeps group/friend paths and local-realm guards; no new mandatory addon dependency. Rank, level and note authorization paths retain their existing checks. Native startup/FPS/disconnect acceptance remains separate.

<div align="center">

# Mortoize's Raid Cooldowns

[![CI](https://github.com/mortoize/RaidCooldowns-WOTLK/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/mortoize/RaidCooldowns-WOTLK/actions/workflows/ci.yml) [![RC release](https://img.shields.io/github/v/release/mortoize/RaidCooldowns-WOTLK?include_prereleases&sort=semver&label=release&style=flat)](https://github.com/mortoize/RaidCooldowns-WOTLK/releases) [![Original WoW 3.3.5a](https://img.shields.io/badge/WoW-3.3.5a-d7b56d?style=flat)](#install-and-update) [![Ten languages](https://img.shields.io/badge/languages-10-76b8e7?style=flat)](#documentation-and-languages)

[![GitHub issues](https://img.shields.io/github/issues/mortoize/RaidCooldowns-WOTLK?style=flat)](https://github.com/mortoize/RaidCooldowns-WOTLK/issues) [![Buy Me a Coffee](https://img.shields.io/badge/Buy_Me_a_Coffee-support-ffdd00?style=flat&logo=buymeacoffee&logoColor=000)](https://buymeacoffee.com/mortoize)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/branding/logo-dark.png">
  <source media="(prefers-color-scheme: light)" srcset="docs/branding/logo-light.png">
  <img src="docs/branding/logo-light.png" alt="Mortoize&#x27;s Raid Cooldowns logo" width="720">
</picture>

**Coordinate raid cooldowns, assignments and encounter tools from one ElvUI workspace.**

[Download RC](https://github.com/mortoize/RaidCooldowns-WOTLK/releases/download/v0.1.7-RC5/RaidCooldowns-WOTLK-0.1.7-RC5.zip) · [Documentation](docs/README.md) · [Report an issue](https://github.com/mortoize/RaidCooldowns-WOTLK/issues) · [Support development](https://buymeacoffee.com/mortoize)

[Features](#features) · [Quick start](#quick-start) · [Install](#install-and-update) · [Languages](#documentation-and-languages) · [Help](#help-and-support)

</div>

## Features

- Prepare encounter-specific cooldown assignments and plans.
- Review personal tasks, targets and observed cooldown availability.
- Use raid tools, Buff Watch and optional Visual Plan modules.
- Manage supported mana rotations, blessings and raid-service workflows.
- Read searchable, ten-language help directly inside `/ec`.

## In-game preview

[![Mortoize's Raid Cooldowns — original WotLK client screenshot](docs/screenshots/raid-cooldowns-available-abilities-hu.png)](docs/screenshots/raid-cooldowns-available-abilities-hu.png)

Original, unmodified native-client capture from an earlier development candidate. [Screenshots, capture versions and explanations](docs/SCREENSHOTS.md).

## Quick start

1. Open `/mrc`, or choose Raid Cooldowns in `/ec`.
2. Choose the encounter and review assignments and required module availability.
3. Review personal tasks and test the plan before a real pull.

## Install and update

**Original World of Warcraft 3.3.5a · build 12340 · Interface 30300 · Lua 5.1.**

<!-- installer-download:start -->
**Download the installable ZIP:** [RaidCooldowns-WOTLK-0.1.7-RC5.zip](https://github.com/mortoize/RaidCooldowns-WOTLK/releases/download/v0.1.7-RC5/RaidCooldowns-WOTLK-0.1.7-RC5.zip)

Current version: **0.1.7-RC5** — RC prerelease. [Release notes and SHA256 checksums](https://github.com/mortoize/RaidCooldowns-WOTLK/releases/tag/v0.1.7-RC5). Use this installer; GitHub's automatic **Source code (zip)** archive is the development checkout.
<!-- installer-download:end -->

Close WoW completely, extract every addon folder from the ZIP directly into `Interface/AddOns`, enable the addon and its dependencies, then restart the entire client. Keep your own WTF/SavedVariables when updating.

Required dependencies: **ElvUI, DBM-Core**. Install their matching original-WotLK versions separately.

<details>
<summary>Included addon folders</summary>

- `Mortoizes_RaidCooldowns`
- `Mortoizes_RaidCooldowns_AQ20`
- `Mortoizes_RaidCooldowns_AQ40`
- `Mortoizes_RaidCooldowns_AhnKahet`
- `Mortoizes_RaidCooldowns_AzjolNerub`
- `Mortoizes_RaidCooldowns_BWL`
- `Mortoizes_RaidCooldowns_BlackTemple`
- `Mortoizes_RaidCooldowns_DrakTharon`
- `Mortoizes_RaidCooldowns_EOE`
- `Mortoizes_RaidCooldowns_ForgeofSouls`
- `Mortoizes_RaidCooldowns_Gruul`
- `Mortoizes_RaidCooldowns_Gundrak`
- `Mortoizes_RaidCooldowns_HallsOfLightning`
- `Mortoizes_RaidCooldowns_HallsOfReflection`
- `Mortoizes_RaidCooldowns_HallsOfStone`
- `Mortoizes_RaidCooldowns_Hyjal`
- `Mortoizes_RaidCooldowns_ICC`
- `Mortoizes_RaidCooldowns_Karazhan`
- `Mortoizes_RaidCooldowns_MC`
- `Mortoizes_RaidCooldowns_Magtheridon`
- `Mortoizes_RaidCooldowns_NAXX`
- `Mortoizes_RaidCooldowns_ONY`
- `Mortoizes_RaidCooldowns_OS`
- `Mortoizes_RaidCooldowns_OldStratholme`
- `Mortoizes_RaidCooldowns_PitofSaron`
- `Mortoizes_RaidCooldowns_RS`
- `Mortoizes_RaidCooldowns_Serpentshrine`
- `Mortoizes_RaidCooldowns_Sunwell`
- `Mortoizes_RaidCooldowns_TOC`
- `Mortoizes_RaidCooldowns_TheEye`
- `Mortoizes_RaidCooldowns_TheNexus`
- `Mortoizes_RaidCooldowns_TheOculus`
- `Mortoizes_RaidCooldowns_TrialoftheChampion`
- `Mortoizes_RaidCooldowns_ULDUAR`
- `Mortoizes_RaidCooldowns_UtgardeKeep`
- `Mortoizes_RaidCooldowns_UtgardePinnacle`
- `Mortoizes_RaidCooldowns_VOA`
- `Mortoizes_RaidCooldowns_VioletHold`
- `Mortoizes_RaidCooldowns_Visual`
- `Mortoizes_RaidCooldowns_ZG`
- `Mortoizes_RaidCooldowns_ZulAman`

</details>

## Documentation and languages

[English](docs/enUS/README.md) · [Magyar](docs/huHU/README.md) · [Deutsch](docs/deDE/README.md) · [Français](docs/frFR/README.md) · [Español (España)](docs/esES/README.md) · [Español (Latinoamérica)](docs/esMX/README.md) · [Русский](docs/ruRU/README.md) · [한국어](docs/koKR/README.md) · [简体中文](docs/zhCN/README.md) · [繁體中文](docs/zhTW/README.md)

Read the [complete manual index](docs/README.md) for settings, examples and troubleshooting. Fresh installations follow the original client language; enGB uses enUS. A manual selection is saved. Hungarian keeps English WoW names and terminology. Additional language catalogs include machine translation; native-speaker review is welcome. CJK/Hangul content requires suitable in-game font coverage.

Open `/ec` → this addon → **Help** for the menu-based guide, language selector and search. The guide stays inside the native ElvUI configuration tree.

## Integrations

Required: ElvUI and DBM-Core. Optional Raid Fails, Raid Helper and supported ecosystem integrations retain their own ownership. Install all encounter/module folders from the bundle together.

## Help and support

[Report a reproducible issue](https://github.com/mortoize/RaidCooldowns-WOTLK/issues) with the addon version, steps and a focused Lua error. See [SUPPORT.md](SUPPORT.md) and [CONTRIBUTING.md](CONTRIBUTING.md) for reporting and translation contributions.

If the addons help you, [Buy Me a Coffee](https://buymeacoffee.com/mortoize) supports their development. Donations are optional.

<details>
<summary>For developers: source layout and validation</summary>

Runtime sources are in `Source/`; portable test/build helpers are in `Development/`. See [TESTING.md](TESTING.md), [CHANGELOG.md](CHANGELOG.md) and [the visual identity assets](docs/branding/README.md).

CI checks original Lua 5.1, the explicit TOC/XML/asset manifest and selected behavioral regressions. Its badge shows workflow status; native rendering, combat/taint and server/raid acceptance are separate checks.

</details>

## Credits and licenses

Original Mortoize code, publication tooling and new artwork use MIT. Inherited code, data, fonts, media and bundled libraries retain their own terms. See [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

### Local performance RC 0.1.7-RC6

This local candidate is not published to GitHub. Install every folder from the installer ZIP, including the optional `Mortoizes_RaidCooldowns_Documentation` folder. Help content loads on first reading; chapter names remain available in the ElvUI tree. All ten languages and saved choices are preserved. Keep existing WTF/SavedVariables. A full client restart discovers the added data folders. Offline checks do not replace native client acceptance.
