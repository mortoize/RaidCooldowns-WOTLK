# Licensing and attribution

Existing source headers, author credits, license texts and provenance documents remain authoritative for their respective files. This migration does not assign a blanket license to the project or relicense third-party material. Dependencies listed in the README are separate projects unless their files are explicitly bundled.

## Existing license files

No standalone license file was present in this source tree. Existing source headers and attribution are retained; no new license is assigned by this migration.

Retain these notices and any file-specific attribution when redistributing the corresponding source or assets.

## Beta62 composition reference data

Factual spell/talent metadata and provenance are described in [ThirdPartyNotices.txt](https://github.com/mortoize/RaidCooldowns-WOTLK/blob/main/Source/Mortoizes_RaidCooldowns/ThirdPartyNotices.txt), which includes the applicable WoWSims MIT notice. Installed RaidComp was used as a coverage reference; its executable code and UI are not bundled.

The fourteen gold/blue toolbar glyphs in `Source/Mortoizes_RaidCooldowns/Media/Tools/` are original MRC vector drawings (2026-11-30); their SVG sources and matching TGA builds are included. They do not change the licensing of bundled third-party assets.

## Publication scope

The root MIT grant covers original Mortoize work only. Existing component headers, author credits and supplied license texts remain authoritative for their files. Separate runtime dependencies are not claimed as Mortoize code.

Component notice files:
- [Source/Mortoizes_RaidCooldowns/ThirdPartyNotices.txt](https://github.com/mortoize/RaidCooldowns-WOTLK/blob/main/Source/Mortoizes_RaidCooldowns/ThirdPartyNotices.txt)
- [Source/Mortoizes_RaidCooldowns_Visual/CREDITS.txt](https://github.com/mortoize/RaidCooldowns-WOTLK/blob/main/Source/Mortoizes_RaidCooldowns_Visual/CREDITS.txt)
- [Source/Mortoizes_RaidCooldowns_Visual/LICENSE.txt](https://github.com/mortoize/RaidCooldowns-WOTLK/blob/main/Source/Mortoizes_RaidCooldowns_Visual/LICENSE.txt)
- [Source/Mortoizes_RaidCooldowns/Libs/LibMortoizeWhisper-1.0/LICENSE.txt](https://github.com/mortoize/RaidCooldowns-WOTLK/blob/main/Source/Mortoizes_RaidCooldowns/Libs/LibMortoizeWhisper-1.0/LICENSE.txt)
- `Source/Mortoizes_RaidCooldowns/Libs/LibMortoizeWrathAPI-1.0/LICENSE`: original Mortoize MIT helper. Its `THIRD_PARTY.json` preserves the embedded public-domain LibStub2 provenance. Exact source commit and per-file hashes are recorded in `Development/wrath-api-vendor-lock.json`.
