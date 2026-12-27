# Custom Stats for macOS

Download [Stats-custom.zip](https://github.com/adambgordon/stats/releases/latest/download/Stats-custom.zip) once the first release is available. Unzip it, quit any running copy of Stats, move `Stats.app` to Applications, and open it. The universal app is ad hoc signed and has no Apple notarization.

## On a new Mac

If Stats has no saved settings, the app loads its embedded preset once. It skips setup, leaves launch at login off, and sets automatic updates to **Never**. It shows three separate menu-bar items where supported by the hardware.

- CPU utilization as a line chart
- Memory pressure as a percentage, colored by the macOS pressure state
- Automatic Power in watts

macOS controls the order. Hold Command and drag an item to move it.

## On a Mac with existing settings

To change only the RAM display, set the RAM **Text** widget to `$pressure.percentage`. Use `$mem.used` to switch back to GB. Both use black or white for normal pressure, orange for warning, and red for critical. macOS reports the state separately, so the colors have no fixed percentage cutoffs.

Installing the app keeps your preferences. To switch to the preset, first use **Export settings** to save a backup somewhere outside the download folder. Then use **Import settings** and choose the `Stats.plist` beside the app. **Import replaces your settings and restarts Stats.** Stats retains its existing remote ID and access tokens.

## Update the preset

The preset is a snapshot. Changes made in Stats stay on that Mac. To carry a change to future builds, edit only the relevant keys in [Stats.plist](Stats.plist) on the `custom` branch. Keep raw exports private. They can contain device details and other personal settings.

## Publish a build

Push `custom` to test a build in [GitHub Actions](https://github.com/adambgordon/stats/actions/workflows/custom-build.yml). Download the ZIP from the run and check it before publishing.

To make a public release, tag the tested commit with a new `custom-*` tag. For example, with the tested commit checked out, run

```sh
git tag custom-3.1.4-1
git push origin refs/tags/custom-3.1.4-1
```

The tag triggers a fresh build and publishes its ZIP as the latest release. The download link above follows the latest release.
