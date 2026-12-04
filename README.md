# dmh12vol

dmh12vol is a command-line utility that connects the rotary encoder
on diymore's DM-H1 to the macOS volume control.

Build it:

```
swiftc dmh12vol.swift -o dmh12vol
```

The run it from the terminal:

```
./dmh12vol
```

> [!NOTE]
> You will need to confirm system permission prompts to let your terminal
> monitor input events and control your computer through the accessibility
> API.

To start the tool at login create `~/Library/LaunchAgents/local.dmh12vol.plist`
and put the following into it:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>local.dmh12vol</string>

    <key>ProgramArguments</key>
    <array>
        <!-- Change to wherever your compiled binary sits. -->
        <string>/Users/jm/Code/dmh12vol/dmh12vol</string>
    </array>

    <key>RunAtLoad</key>
    <true/>

    <key>KeepAlive</key>
    <true/>

    <key>StandardOutPath</key>
    <!-- Change to wherever you want the logs to be stored. -->
    <string>/Users/jm/Code/dmh12vol/dmh12vol.log</string>

    <key>StandardErrorPath</key>
    <!-- Change to wherever you want the logs to be stored. -->
    <string>/Users/jm/Code/dmh12vol/dmh12vol-error.log</string>
</dict>
</plist>
```

Install the launch agent:

```
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.dmh12vol.plist
```

> [!NOTE]
> You will need to confirm system permission prompts to let the binary
> monitor input events and control your computer through the accessibility
> API.

Restart the launch agent:

```
launchctl kickstart -k gui/$(id -u)/local.dmh12vol
```

Remove the launch agent:

```
launchctl bootout gui/$(id -u)/local.dmh12vol
```
