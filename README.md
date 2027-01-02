# Human Life Simulator

Every two years you share a few pieces of time between family, learning, work, health, friends and joy, and one of 75 small stories asks for a choice. Choices open later stories. A life ends gently between 70 and 96, and you pass one thing on to the next life in the family. There is no money and no score.

A BanianTree Games project, made with Godot 4.7.2. See [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md) for what is done and what is not.

## Play and change it
Open the folder in Godot 4.7.2 and press Play, or use a Codespace. Space lives the next two years, 1 to 4 switch tabs. A switches the autopilot, S changes the speed. Drag, or use the left and right arrows, to turn the 3D view.

```bash
godot --headless --path . --import
godot --headless --path . -s tests/run_tests.gd
godot --headless --path . res://tests/smoke.tscn
```

- Rules: `scripts/game.gd`. Picture area: `scripts/stage.gd`. Screen: `scripts/main.gd`.
- Numbers: `configurations/game.json`. Texts: `localization/en.json`. Both are written by `tools/build_events.py`; change the stories there.
- 3D models are made by `tools/build_models.py` (Blender, `-b --factory-startup -P`) into `assets/models.bin`. Pictures for cards are cut by `tools/build_art.py`, sounds are made by `tools/build_audio.py`.
- The shared code in `addons/bt_engine` is copied from [baniantree-game-engine](https://github.com/tgopinath1992/baniantree-game-engine) by `tools/sync_engine.sh`. Do not edit it here.

Every push is tested and built in the cloud. Code and art are all rights reserved, see [LICENSE](LICENSE) and [ASSET_LICENSES.md](ASSET_LICENSES.md).
