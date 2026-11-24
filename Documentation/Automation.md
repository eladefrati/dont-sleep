# Don't Sleep! Automation

## URL Scheme

Don't Sleep! supports the `dontsleep:///` URL scheme to activate and deactivate the app externally.

### activate

```
dontsleep:///activate
```

Activates and prevents sleep for the configured default duration.

#### activate?seconds=X

```
dontsleep:///activate?seconds=30
```

Activates and prevents sleep for exactly 30 seconds.

#### activate?minutes=X

```
dontsleep:///activate?minutes=5
```

Activates and prevents sleep for exactly 5 minutes.

#### activate?hours=X

```
dontsleep:///activate?hours=2
```

Activates and prevents sleep for exactly 2 hours.

_Please note: the seconds, minutes and hours parameters cannot be combined at the moment._

### deactivate

```
dontsleep:///deactivate
```

Deactivates and allows the system to go to sleep.

### toggle

```
dontsleep:///toggle
```

Toggles the activation state between activated and deactivated.

## Command Line Usage

The URL scheme can be used together with the `open` command to control Don't Sleep! from the command line.

```
open -g "dontsleep:///activate"
open -g "dontsleep:///activate?seconds=30"
open -g "dontsleep:///deactivate"
open -g "dontsleep:///toggle"
```
