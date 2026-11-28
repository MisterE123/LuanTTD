# LuanTTD license and source inventory

LuanTTD is an independent transport simulation for Luanti. It is not an
official OpenTTD release or endorsed by OpenTTD or the original Transport
Tycoon publishers. This notice records distribution terms; it does not
relicense third-party work.

| Shipped material | License and attribution | Preferred source |
| --- | --- | --- |
| Integrated LuanTTD code, including translated OpenTTD rules and data | [GPL-2.0-only](../LICENSE); credit the LuanTTD and OpenTTD contributors and preserve component-specific notices | Lua in `mods/`; generators in `tools/`; upstream references below |
| Original LuanTTD models, textures, icons, menu images and screenshots | [GPL-2.0-only](../LICENSE), except where an asset has a separate notice | [Editable Blender files and model notes](../art/README.md), procedural texture and [menu art tools](MAIN_MENU.md) |
| Original service and sightseeing effects | [GPL-2.0-only](../LICENSE) | [Service sound generator](../tools/build_service_sounds.py), [sightseeing audio generator](../tools/build_sightseeing_plane_audio.py) |
| OpenSFX 1.0.3 Vorbis effects (`stock_sfx_00`–`stock_sfx_48`, hex) | OpenSFX sound set: CC BY-SA 3.0 Unported. Preserve the [per-sample credits and licenses](../third_party/opensfx/opensfx.psfo) and [upstream license texts](../third_party/opensfx/LICENSE.txt). | [Pinned OpenSFX WAVs](https://github.com/OpenTTD/OpenSFX/tree/1.0.3/src/wav), [source checksums](../third_party/opensfx/source-sha256.txt) and [conversion instructions](STOCK_AUDIO.md) |
| OpenMSX 0.4.2 Vorbis music (`menu/theme.ogg` and `openmsx_01`–`openmsx_30`) | [GPL-2.0-only](../third_party/openmsx/LICENSE.txt); © 2010–2021 OpenMSX authors. See [per-track credits](../third_party/openmsx/themes.list) and [title credit](../third_party/openmsx/TITLE.md). | [Exact MIDI sources](../third_party/openmsx), [TimGM6mb SoundFont and copyright notice](../third_party/openmsx/TimGM6mb-debian-copyright.txt), and [rendering instructions](STOCK_AUDIO.md) |

The OpenSFX attribution descriptor is upstream release material. The
OpenSFX project offers its non-audio files under GPL-2.0-or-later or
CDDL-1.1, as described in its [release notice](https://github.com/OpenTTD/OpenSFX/tree/1.0.3).
Those terms do not change the license of the audio. DejaVu Sans was used to
rasterize the menu lettering; [the font](https://dejavu-fonts.github.io/)
is an authoring dependency and no font files are bundled. The TimGM6mb
instrument set is a rendering dependency; no SoundFont or synthesizer
binary is included in the Luanti game.

## Derived OpenTTD code and data

LuanTTD contains adapted Lua ports and data from
[OpenTTD 16.0-RC1](https://github.com/OpenTTD/OpenTTD/tree/16.0-RC1)
(pinned source commit `07b339c0aaeb0a87be9490b2f1c3f17c6b00b837`)
and earlier ports from [OpenTTD 14.1](https://github.com/OpenTTD/OpenTTD/tree/14.1).
Copyright remains with the OpenTTD contributors as identified in the
upstream sources. The [OpenTTD license](COPYING.OpenTTD.md) is supplied here.
[State of the Port](PORTING.md) and the source headers identify what was
translated, adapted to Luanti, or independently implemented.

The repository does not ship the OpenTTD or Luanti executables, proprietary
Transport Tycoon assets, or OpenGFX sprite sets. OpenGFX and other references
consulted for visual study are documented in [the model notes](../art/README.md);
they are not offered for redistribution as LuanTTD art.
