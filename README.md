# Don't Sleep!

A menu bar app for macOS 12 and later that keeps your Mac awake, for a set time or until you turn it off, and can put it to sleep when the time is up. It started as a fork of [KeepingYouAwake](https://github.com/newmarcel/KeepingYouAwake) by Marcel Dierkes and keeps that app's core, a wrapper around Apple's `caffeinate` tool. The panel and the icons are its own. In the panel you choose, for each run, whether the display may sleep and whether the Mac goes to sleep when time is up, and you can change either while the run goes. Don't Sleep! takes no changes from upstream.

<img src="Documentation/Screenshots/panel.png" width="286" alt="The panel, with the duration field, the two switches and the Activate button">

What it adds:

- Clicking the menu bar icon opens the panel. Type a duration or a time of day, set the two switches, then choose Activate. Option-click starts or stops a run without the panel, and Control-click opens Settings.
- You choose for each run whether the display may sleep, and you can change it while the run goes. Settings holds the default.
- It can put the Mac to sleep when time is up. A notification with a Cancel button appears first, and the Mac goes to sleep 30 seconds later unless you cancel. Stopping a run yourself never puts the Mac to sleep. This works only when the app may show notifications.
- No auto-updates.

It does not keep a MacBook with a closed lid awake.

## Using it

The menu bar icon is an outlined cup while the Mac may sleep, and a filled cup with steam while Don't Sleep! keeps it awake.

<img src="Documentation/Screenshots/menu-bar-icon-off.png" width="27" alt="The menu bar icon while off"> <img src="Documentation/Screenshots/menu-bar-icon-on.png" width="27" alt="The menu bar icon while on">

Click the icon to open the panel. Type how long to stay awake, as a duration like `1h30` or `90m` or a time like `until 18:00`, or pick one from the list. Then choose Activate. Option-click the icon to start or stop a run with your defaults without opening the panel. Control-click it to open Settings.

### The two switches

- **Allow the display to sleep**. The Mac stays awake, but the screen may turn off.
- **Put the Mac to sleep when time is up**. When a timed run ends, a notification appears with a Cancel button, and the Mac goes to sleep 30 seconds later unless you cancel. Stopping a run yourself with Deactivate never puts the Mac to sleep.

Each time the panel opens, both switches start from the defaults in the Advanced tab of Settings. What you set in the panel applies to that run only. Option-click always uses the defaults.

<img src="Documentation/Screenshots/settings-advanced.png" width="562" alt="The Advanced tab of Settings, with the defaults for both switches">

### Changing a run while it goes

While a run goes, the panel shows how long is left and both switches. Flipping either switch changes the current run at once. The display starts or stops being allowed to sleep, and the Mac will or won't go to sleep at the end.

<img src="Documentation/Screenshots/panel-running.png" width="315" alt="The panel during a run, with the time left and both switches">

### When the sleep switch is greyed out

- **The duration is Indefinitely, or the field doesn't hold a valid duration**. A run with no end has no time to be up. For the same reason, the switch in the running panel is greyed out during a run with no end.
- **The app's notifications are off**. The Cancel button is in the notification, so without the notification the Mac would go to sleep with no warning and no way to stop it. The panel says "Notifications are off, so the Mac won't be put to sleep." and shows an **Allow Notifications…** link to the system's notification settings. The default in the Advanced tab of Settings is greyed out too.

### When time is up

The notification appears, and its Cancel button shows when you hover over it. The panel shows the countdown with its own Cancel button.

<img src="Documentation/Screenshots/panel-sleep-countdown.png" width="311" alt="The panel showing the countdown to sleep with a Cancel button">
<img src="Documentation/Screenshots/notification-time-up.png" width="369" alt="The notification when time is up">

## Building

The project signs ad hoc, Xcode's "Sign to Run Locally", so it builds without an Apple developer account:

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

Based on [KeepingYouAwake](https://github.com/newmarcel/KeepingYouAwake) by Marcel Dierkes. Released under the MIT licence, see [LICENSE](./LICENSE).
