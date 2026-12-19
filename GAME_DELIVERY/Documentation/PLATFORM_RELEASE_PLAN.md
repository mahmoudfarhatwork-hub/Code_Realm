# Platform release plan

## V1 — Windows desktop only

V1 is the first shipping target and must not be blocked by Android/iOS work.

Required for V1:
- Windows x86_64 desktop build.
- Keyboard and mouse controls.
- Resizable desktop window and tested 16:9 layouts.
- Local save, backup recovery, and no account/network dependency for the first playable release.
- Godot 4.8 Compatibility renderer validated on the minimum supported Windows hardware.
- Windows export preset, export templates, EXE, installer, and clean-machine verification.
- Automated Godot import/runtime tests plus manual desktop playthrough.
- Arabic RTL and English LTR review at common desktop resolutions.

Not part of V1:
- Android APK/AAB.
- iOS IPA.
- Touch joystick/buttons.
- Mobile store signing or submission.
- Mobile-specific lifecycle and power optimization.

## V2 — Android and iOS

V2 begins after V1 acceptance. It is a mobile adaptation, not merely the same desktop EXE exported to a phone.

Required V2 work:
1. Add on-screen movement joystick or equivalent touch navigation.
2. Add touch buttons for jump, interact, map, pause, and context-sensitive actions.
3. Redesign HUD, menus, lesson panels, and tile selection for portrait/landscape safe areas.
4. Validate minimum tap target sizes, scrolling, text size, Arabic RTL, and accessibility.
5. Handle pause/resume, app backgrounding, interrupted saves, device rotation, and storage permissions.
6. Profile CPU, GPU, memory, thermal load, and battery usage on real target devices.
7. Add Android and iOS export presets, signing configuration, and release packaging.
8. Run device tests on representative Android phones and iPhones/iPads.

## Shared architecture rule

Gameplay reads logical actions through Godot InputMap rather than checking physical key codes throughout gameplay logic. V1 supplies keyboard/mouse bindings. V2 adds touch controls that emit the same logical actions. Do not implement mobile UI or claim mobile readiness in the V1 milestone.

## Release gates

V1 is accepted only when the Windows build installs, launches, saves/restores, completes the first learning loop, and passes desktop acceptance tests on a clean machine.

V2 is accepted only after device-level input, layout, lifecycle, performance, and Android/iOS package tests pass.
