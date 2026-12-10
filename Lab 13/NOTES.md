# Lab 13 Notes

## Part 1

1. On `docs.flutter.dev/ui/animations` the first question in the decision tree asks if your animation is more like a drawing (custom painter or Lottie/Rive) or built from normal widgets.

2. In the T2 table the three rows that still use an `AnimationController` under the hood even though you dont create it yourself are `3 · Pre-canned` (`animations` package), `8 · Shared element` (`Hero`), and `10 · Animated list` (`AnimatedList`).

3. After setting `timeDilation = 5.0`, the `MaterialPageRoute` page slide transition when pushing a demo screen and the `InkWell` ripple when tapping a list row both ran 5x slower too.

## Part 2

For T4 `Curves.easeOutBack` on `AnimatedPadding` made the padding go a bit past its target size and bounce back. For T5 removing `ValueKey(count)` broke the `AnimatedSwitcher` animation because Flutter saw the same `Text` widget type and just updated the text without fading or scaling.

1. If i tap the FAB twice quickly while the box is growing it doesnt jump or restart from zero, it turns right around from whatever size and color its currently showing. So implicit animations always start from the live current value.

2. Setting `begin: 0.5` in `TweenAnimationBuilder` only gets used on the very first build before a value exists. Once the widget has built the first time `begin` is ignored and every `setState` starts from where it currently is.

3. `elasticOut` makes the logo shoot past the end and bounce back. Yes its still just a tween between `0` and `1`, only the curve bends `t` briefly past `1.0`.

## Part 3

1. Pressing Repeat and going back with `_controller.dispose()` commented out throws `FlutterError: _ExplicitDemoState#... was disposed with an active Ticker.` caused by the `AnimationController` field still keeping a live ticker on `SingleTickerProviderStateMixin`.

2. Changing `damping: 12` to `damping: 30` stops all bouncing so the card just slides back to center and stops. With `stiffness: 180` and `mass: 1`, `2 * sqrt(180 * 1)` gives about `26.83`, so any damping around `26.8` or more gives no overshoot.

3. In the staggered sample `_width` (`0.25..0.6`) and `_radius` (`0.5..0.8`) overlap between `0.5` and `0.6`. Changing them to `(0.0, 0.25)`, `(0.25, 0.50)`, `(0.50, 0.75)`, and `(0.75, 1.0)` makes every part run strictly one after another.

4. `AnimatedBuilder` only rebuilds the widget inside its `builder` callback every tick, whereas calling `setState` in `addListener` rebuilds the whole screen (`Scaffold`, `AppBar`, everything) every single frame.

## Part 4

For T14 switching the shopping list to `AnimatedGrid` changed `GlobalKey<AnimatedListState>` to `GlobalKey<AnimatedGridState>` and needed a `SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2)`, while the `insertItem` and `removeItem` calls stayed the same.

1. Giving two `Hero` widgets the same tag on one screen throws `'There are multiple heroes that share the same tag within a subtree.'` the moment you tap to push a route.

2. `removeItem` needs a builder because `_items.removeAt(index)` already deleted the entry from our list, so we pass the removed item into the builder so it can stay visible while fading and shrinking out.

3. `SharedAxisTransition` tells the user two screens sit next to each other in order, which fits multi-step onboarding (`Back` / `Next`). `FadeThroughTransition` is for unrelated views like bottom nav tabs (`Inbox` / `Starred`).

## Part 5

Assets and licences:
- Lottie (`assets/lottie/heart.json`): `TwitterHeartButton.json` from `xvrh/lottie-flutter` (`https://github.com/xvrh/lottie-flutter/blob/master/example/assets/TwitterHeartButton.json`), MIT License.
- Rive (`assets/rive/little_machine.riv`): `little_machine.riv` from `rive-app/rive-flutter` (`https://github.com/rive-app/rive-flutter/blob/master/example/assets/little_machine.riv`), MIT License.

1. Removing `super(repaint: progress)` stops the wave from moving at all. Changing `shouldRepaint` to return `true` doesnt fix it because `shouldRepaint` only runs when `build` passes a new painter object, and nothing calls `setState` on animation ticks.

2. In `assets/lottie/heart.json`, `fr` is `60`, `ip` is `0`, and `op` is `116`. `(116 - 0) / 60 = 1.933` seconds (about `1933 ms`), which matches `composition.duration`.

3. A Rive state machine can react to live triggers, booleans or number inputs and blend between states while playing, whereas Lottie just plays one fixed timeline forward or in reverse.

4. `CustomPainter` is better than Lottie when you want minimal file size with no extra asset, need colors driven dynamically by the app theme, or want to draw shapes from live numbers like a progress ring or chart.

## Checkpoint Questions

1. On screen refresh the engine pings the `Ticker` owned by `_ExplicitDemoState` (via `SingleTickerProviderStateMixin` in `lib/demos/explicit_demo.dart`). That ticks `_controller` (`AnimationController` in `lib/demos/explicit_demo.dart`), then `_turns` (`CurvedAnimation` in `lib/demos/explicit_demo.dart`) applies `Curves.easeInOut`, and `RotationTransition` (`lib/demos/explicit_demo.dart`) tells its underlying `RenderTransform` render object to rotate the `FlutterLogo`.

2. `ImplicitDemo` (`AnimatedContainer`, `AnimatedOpacity`) uses implicit animation because it just toggles between two end states on a bool flip. `ExplicitDemo` uses an explicit `AnimationController` because the screen needs Forward, Reverse, Repeat, Stop and Slider scrubbing. You switch from implicit to explicit whenever you need playback control, looping, or multiple steps synced to one timeline.

3. A `Tween` decides the begin and end output values, and a `Curve` changes how fast normalized time `t` moves from `0` to `1`. For `Tween<double>(begin: 100, end: 200)` at half duration (`t = 0.5`), `Curves.linear` gives `150.0`, while `Curves.easeIn` moves slower early on so the value at half duration is smaller than `150`.

4. A `Hero` needs the exact same `tag` string on both routes; if its missing it wont fly, and if duplicated on the same route Flutter throws a duplicate tag error during navigation. An `AnimatedList` needs its `GlobalKey<AnimatedListState>` plus calling `insertItem` / `removeItem` right after changing `_items`; if they get out of sync the list shows the wrong row or throws a `RangeError`.

5. Every `AnimationController` has to be disposed in `dispose()` because it holds a live `Ticker`; skipping it throws `disposed with an active Ticker` in debug and leaks memory in release. `vsync` ties the ticker to screen refreshes and pauses it when the widget is off screen so hidden animations dont waste battery.
