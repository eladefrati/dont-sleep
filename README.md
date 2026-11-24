# Don't Sleep!

A menu bar app for macOS 12 and later that keeps your Mac awake, for a set time or until you turn it off. It is a fork of [KeepingYouAwake](https://github.com/newmarcel/KeepingYouAwake) by Marcel Dierkes, and like it, a small wrapper around Apple's `caffeinate` tool.

What it adds:

- Clicking the menu bar icon opens a panel: type a duration or a time of day, choose whether the display may sleep, then Activate. Option-click turns it on or off directly; Control-click opens the settings.
- Whether the display may sleep is chosen per activation, and can be changed while one runs. The setting is the default.
- It can put the Mac to sleep when time is up. A notification with a Cancel button appears first, and the Mac sleeps 30 seconds later unless you cancel. A manual stop never puts it to sleep. This needs the app's notifications to be allowed.
- No auto-updates. It is maintained on its own and takes no changes from upstream.

It does not keep a MacBook with a closed lid awake.

## Building

The project signs ad hoc ("Sign to Run Locally"), so it builds without an Apple developer account:

```
xcodebuild build -workspace DontSleep.xcworkspace -scheme DontSleep \
  -configuration Release -derivedDataPath build
```

The app is `build/Build/Products/Release/Don't Sleep!.app`.

To sign with your own team, put the settings in an untracked `Local.xcconfig` and add `-xcconfig Local.xcconfig` to the command:

```
DEVELOPMENT_TEAM = <your team id>
CODE_SIGN_STYLE = Manual
CODE_SIGN_IDENTITY = Apple Development
PROVISIONING_PROFILE_SPECIFIER =
```

To run the tests:

```
xcodebuild test -workspace DontSleep.xcworkspace -scheme DontSleep -derivedDataPath build
```

## Credits and licence

Based on [KeepingYouAwake](https://github.com/newmarcel/KeepingYouAwake) by Marcel Dierkes. Released under the MIT licence; see [LICENSE](./LICENSE).
