//
//  Kit.swift
//  Tests
//
//  Created by Serhiy Mytrovtsiy on 04/07/2026.
//  Using Swift 6.0.
//  Running on macOS 26.5.
//
//  Copyright © 2026 Serhiy Mytrovtsiy. All rights reserved.
//

import AppKit
import XCTest
@testable import Kit

class KitTests: XCTestCase {
    func testIsNewestVersion_release() throws {
        XCTAssertFalse(isNewestVersion(currentVersion: "v2.11.0", latestVersion: "v2.11.0"))
        XCTAssertTrue(isNewestVersion(currentVersion: "v2.11.0", latestVersion: "v2.11.1"))
        XCTAssertFalse(isNewestVersion(currentVersion: "v2.11.1", latestVersion: "v2.11.0"))
        XCTAssertTrue(isNewestVersion(currentVersion: "v2.11.0", latestVersion: "v2.12.0"))
        XCTAssertFalse(isNewestVersion(currentVersion: "v2.12.0", latestVersion: "v2.11.5"))
        XCTAssertTrue(isNewestVersion(currentVersion: "v2.11.0", latestVersion: "v3.0.0"))
        XCTAssertFalse(isNewestVersion(currentVersion: "v3.0.0", latestVersion: "v2.99.99"))
    }
    
    func testIsNewestVersion_beta() throws {
        XCTAssertFalse(isNewestVersion(currentVersion: "v2.11.0-beta1", latestVersion: "v2.11.0-beta1"))
        XCTAssertFalse(isNewestVersion(currentVersion: "v2.11.0-beta2", latestVersion: "v2.11.0-beta1"))
        XCTAssertTrue(isNewestVersion(currentVersion: "v2.11.0-beta1", latestVersion: "v2.11.0-beta2"))
        XCTAssertTrue(isNewestVersion(currentVersion: "v2.11.0-beta1", latestVersion: "v2.11.0"))
        XCTAssertFalse(isNewestVersion(currentVersion: "v2.11.0-beta1", latestVersion: "v2.10.9"))
        XCTAssertFalse(isNewestVersion(currentVersion: "v2.11.0", latestVersion: "v2.11.1-beta1"))
        XCTAssertTrue(isNewestVersion(currentVersion: "v2.11.0-beta1", latestVersion: "v2.11.1-beta1"))
    }
    
    func testIsNewestVersion_malformed() throws {
        XCTAssertFalse(isNewestVersion(currentVersion: "v3", latestVersion: "v3.0.0"))
        XCTAssertTrue(isNewestVersion(currentVersion: "v3", latestVersion: "v3.0.1"))
        XCTAssertFalse(isNewestVersion(currentVersion: "v3.0", latestVersion: "v3.0.0"))
        XCTAssertFalse(isNewestVersion(currentVersion: "", latestVersion: ""))
    }
    
    func testUnitsGetReadableSpeed_byte() throws {
        XCTAssertEqual(Units(bytes: 0).getReadableSpeed(base: .byte), "0 KB/s")
        XCTAssertEqual(Units(bytes: 999).getReadableSpeed(base: .byte), "0 KB/s")
        XCTAssertEqual(Units(bytes: 1_000).getReadableSpeed(base: .byte), "1 KB/s")
        XCTAssertEqual(Units(bytes: 500_000).getReadableSpeed(base: .byte), "500 KB/s")
        XCTAssertEqual(Units(bytes: 2_500_000).getReadableSpeed(base: .byte), "2.5 MB/s")
        XCTAssertEqual(Units(bytes: 150_000_000).getReadableSpeed(base: .byte), "150 MB/s")
        XCTAssertEqual(Units(bytes: 2_000_000_000).getReadableSpeed(base: .byte), "2.0 GB/s")
        XCTAssertEqual(Units(bytes: 2_000_000_000_000).getReadableSpeed(base: .byte), "2.0 TB/s")
        XCTAssertEqual(Units(bytes: -5).getReadableSpeed(base: .byte), "0 KB/s")
    }
    
    func testUnitsGetReadableSpeed_bit() throws {
        XCTAssertEqual(Units(bytes: 100).getReadableSpeed(base: .bit), "0 Kb/s")
        XCTAssertEqual(Units(bytes: 50_000).getReadableSpeed(base: .bit), "400 Kb/s")
        XCTAssertEqual(Units(bytes: 500_000).getReadableSpeed(base: .bit), "4.0 Mb/s")
        XCTAssertEqual(Units(bytes: 200_000_000).getReadableSpeed(base: .bit), "1.6 Gb/s")
        XCTAssertEqual(Units(bytes: 200_000_000_000).getReadableSpeed(base: .bit), "1.6 Tb/s")
    }
    
    func testUnitsGetReadableSpeed_fixedUnit() throws {
        XCTAssertEqual(Units(bytes: 500_000).getReadableSpeed(base: .byte, unit: "KB"), "500.00 KB/s")
        XCTAssertEqual(Units(bytes: 500_000).getReadableSpeed(base: .byte, unit: "MB"), "0.50 MB/s")
        XCTAssertEqual(Units(bytes: 500_000).getReadableSpeed(base: .bit, unit: "MB"), "4.00 Mb/s")
        XCTAssertEqual(Units(bytes: 1_250_000_000).getReadableSpeed(base: .byte, unit: "GB"), "1.25 GB/s")
        XCTAssertEqual(Units(bytes: 1_250_000_000_000).getReadableSpeed(base: .byte, unit: "TB"), "1.25 TB/s")
    }
    
    func testUnitsGetReadableSpeed_fixedUnitZero() throws {
        for unit in ["KB", "MB", "GB", "TB"] {
            for base in [DataSizeBase.byte, .bit] {
                XCTAssertEqual(Units(bytes: 0).getReadableSpeed(base: base, unit: unit, omitUnits: true), "0.00")
                XCTAssertEqual(Units(bytes: 1).getReadableSpeed(base: base, unit: unit, omitUnits: true), base == .bit && unit == "KB" ? "0.01" : "0.00")
            }
        }
    }
    
    func testUnitsGetReadableSpeed_fixedUnitPrecision() throws {
        XCTAssertEqual(Units(bytes: 4_900).getReadableSpeed(unit: "MB"), "0.00 MB/s")
        XCTAssertEqual(Units(bytes: 5_100).getReadableSpeed(unit: "MB"), "0.01 MB/s")
        XCTAssertEqual(Units(bytes: 10_000).getReadableSpeed(unit: "MB"), "0.01 MB/s")
        XCTAssertEqual(Units(bytes: 350_000).getReadableSpeed(unit: "MB"), "0.35 MB/s")
        XCTAssertEqual(Units(bytes: 1_260_000).getReadableSpeed(unit: "MB"), "1.26 MB/s")
        XCTAssertEqual(Units(bytes: 9_999_000).getReadableSpeed(unit: "MB"), "10.00 MB/s")
        XCTAssertEqual(Units(bytes: 12_340_000).getReadableSpeed(unit: "MB"), "12.34 MB/s")
        XCTAssertEqual(Units(bytes: 99_999_000).getReadableSpeed(unit: "MB"), "100.00 MB/s")
        XCTAssertEqual(Units(bytes: 123_450_000).getReadableSpeed(unit: "MB"), "123.45 MB/s")
        XCTAssertEqual(Units(bytes: 1_000_000_000).getReadableSpeed(unit: "KB"), "1000000.00 KB/s")
    }
}

class MiniPowerTests: XCTestCase {
    private final class RedrawProbe: Mini {
        var requestedRedraw = false
        override var needsDisplay: Bool {
            get { super.needsDisplay }
            set {
                if newValue { self.requestedRedraw = true }
                super.needsDisplay = newValue
            }
        }
    }
    private func drainRedraws() {
        let drained = self.expectation(description: "Main queue redraw requests completed")
        DispatchQueue.main.async { drained.fulfill() }
        self.wait(for: [drained], timeout: 2)
    }
    func testChargingInputTakesPriority() {
        let reading = MiniPower(input: 46.5, draw: 12, charging: { true })
        XCTAssertEqual(reading.text, "47W")
        XCTAssertEqual(reading.symbol, "bolt.fill")
    }
    func testAveragesFreshRawWattsAcrossTimerJitter() {
        var power = MiniPowerAverage()
        func update(_ input: Double, at time: TimeInterval) -> Bool {
            power.update(MiniPower(input: input, draw: nil, charging: { true }), at: time)
        }
        XCTAssertTrue(update(47, at: 0))
        XCTAssertEqual(power.displayed?.text, "47W")
        XCTAssertFalse(update(10.49, at: 1))
        XCTAssertFalse(update(10.49, at: 2))
        XCTAssertEqual(power.displayed?.text, "47W")
        XCTAssertTrue(update(11.49, at: 2.97))
        XCTAssertEqual(power.displayed?.text, "11W")
        XCTAssertFalse(update(14, at: 4))
        XCTAssertFalse(update(10, at: 5))
        XCTAssertFalse(update(9, at: 6))
        XCTAssertFalse(update(18, at: 7))
        XCTAssertFalse(update(18, at: 8))
        XCTAssertTrue(update(18, at: 9))
        XCTAssertEqual(power.displayed?.text, "18W")
        XCTAssertTrue(update(12, at: 800_000_003.2))
        XCTAssertTrue(update(45, at: 800_000_006))
        XCTAssertEqual(power.displayed?.text, "45W")
        XCTAssertTrue(update(15, at: 800_000_009.01))
        XCTAssertEqual(power.displayed?.text, "15W")
    }
    func testSourceChangesDiscardPendingSamples() {
        var power = MiniPowerAverage()
        let charging = MiniPower(input: 47, draw: 8, charging: { true })
        let plugged = MiniPower(input: 18, draw: 9, charging: { false })
        let battery = MiniPower(input: 0, draw: 12, charging: { false })
        let missing = MiniPower(input: nil, draw: nil, charging: { nil })
        XCTAssertTrue(power.update(charging, at: 0))
        XCTAssertFalse(power.update(charging, at: 1))
        XCTAssertTrue(power.update(plugged, at: 2))
        XCTAssertEqual(power.displayed?.text, "18W")
        XCTAssertFalse(power.update(plugged, at: 3))
        XCTAssertTrue(power.update(battery, at: 4))
        XCTAssertEqual(power.displayed?.text, "12W")
        XCTAssertFalse(power.update(battery, at: 5))
        XCTAssertTrue(power.update(missing, at: 6))
        XCTAssertEqual(power.displayed?.text, "—")
        XCTAssertTrue(power.update(battery, at: 7))
        XCTAssertFalse(power.update(battery, at: 8))
        XCTAssertFalse(power.update(battery, at: 9))
        XCTAssertTrue(power.update(MiniPower(input: 0, draw: 21, charging: { nil }), at: 10))
        XCTAssertEqual(power.displayed?.text, "15W")
    }
    func testTimeDiscontinuityStartsFresh() {
        for time: TimeInterval in [0, 30] {
            var power = MiniPowerAverage()
            let first = MiniPower(input: 100, draw: nil, charging: { true })
            let fresh = MiniPower(input: 14, draw: nil, charging: { true })
            XCTAssertTrue(power.update(first, at: 1))
            XCTAssertFalse(power.update(first, at: 2))
            XCTAssertTrue(power.update(fresh, at: time))
            XCTAssertEqual(power.displayed?.text, "14W")
        }
    }
    @MainActor
    func testAutomaticWidthAcrossPowerStates() {
        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: 128, pixelsHigh: 64, bitsPerSample: 8, samplesPerPixel: 4,
            hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
        ) else { return XCTFail("Cannot create bitmap") }
        bitmap.size = NSSize(width: 64, height: 32)
        guard let context = NSGraphicsContext(bitmapImageRep: bitmap) else { return XCTFail("Cannot create drawing context") }
        let previous = NSGraphicsContext.current
        NSGraphicsContext.current = context
        defer { NSGraphicsContext.current = previous }
        let samples: [(Double?, Double?, Bool)] = [(0, 9, false), (95, 9, false), (100, 12, true), (nil, nil, false)]
        var wattEdge: Int?
        for (input, draw, charging) in samples {
            context.cgContext.clear(CGRect(origin: .zero, size: bitmap.size))
            let widget = Mini(title: "Sensor", config: nil, preview: true)
            widget.setPower(input: input, draw: draw, charging: { charging })
            widget.draw(widget.bounds)
            XCTAssertEqual(widget.shadowSize.width, 47)
            let columnHeights = (0..<bitmap.pixelsWide).map { x in
                (0..<bitmap.pixelsHigh).filter { y in
                    (bitmap.colorAt(x: x, y: y)?.alphaComponent ?? 0) > 0.06
                }.count
            }
            let ink = columnHeights.drop(while: { $0 == 0 })
            guard let edge = ink.lastIndex(where: { $0 > 0 }) else { return XCTFail("Missing power reading") }
            guard input != nil else {
                XCTAssertGreaterThan(ink.startIndex, bitmap.pixelsWide / 2)
                continue
            }
            if input == 0 {
                let battery = ink.prefix(while: { $0 > 0 })
                // The 2× bitmap should contain a solid 5 × 12 pt silhouette, including the tip.
                XCTAssertEqual(battery.count, 10)
                XCTAssertEqual(battery.max(), 24)
            }
            if let wattEdge { XCTAssertEqual(edge, wattEdge) }
            wattEdge = edge
        }
    }
    @MainActor
    func testSameWattsRedrawOnSourceChange() {
        let widget = RedrawProbe(title: "Sensor", config: nil, preview: true)
        widget.setPower(input: 12, draw: 9, charging: { true })
        self.drainRedraws()
        widget.requestedRedraw = false
        widget.setPower(input: 12, draw: 9, charging: { true })
        self.drainRedraws()
        XCTAssertFalse(widget.requestedRedraw)
        widget.setPower(input: 12, draw: 9, charging: { false })
        self.drainRedraws()
        XCTAssertTrue(widget.requestedRedraw)
        widget.requestedRedraw = false
        widget.setPower(input: 0, draw: 12, charging: { false })
        self.drainRedraws()
        XCTAssertTrue(widget.requestedRedraw)
    }
    @MainActor
    func testManualRedrawOnlyWhenValueChanges() {
        let widget = RedrawProbe(title: "Sensor", config: nil, preview: true)
        widget.setValue(0.12)
        self.drainRedraws()
        widget.requestedRedraw = false
        widget.setValue(0.12)
        self.drainRedraws()
        XCTAssertFalse(widget.requestedRedraw)
        widget.setValue(0.19)
        self.drainRedraws()
        XCTAssertTrue(widget.requestedRedraw)
    }
    @MainActor
    func testUnchangedManualValueClearsPower() {
        let widget = RedrawProbe(title: "Sensor", config: nil, preview: true)
        widget.setValue(0.12)
        widget.setPower(input: 12, draw: 9, charging: { true })
        self.drainRedraws()
        widget.requestedRedraw = false
        widget.setValue(0.12)
        self.drainRedraws()
        XCTAssertTrue(widget.requestedRedraw)
        widget.requestedRedraw = false
        widget.setPower(input: 12, draw: 9, charging: { true })
        self.drainRedraws()
        XCTAssertTrue(widget.requestedRedraw)
    }
    func testInputWithoutChargingShowsPlug() {
        for charging: Bool? in [false, nil] {
            let reading = MiniPower(input: 0.5, draw: nil, charging: { charging })
            XCTAssertEqual(reading.text, "1W")
            XCTAssertEqual(reading.symbol, "powerplug.portrait.fill")
        }
    }
    func testNoUsableInputShowsDraw() {
        let inputs: [Double?] = [nil, -1, 0, 0.49, .nan, .infinity, .greatestFiniteMagnitude]
        for input in inputs {
            let reading = MiniPower(input: input, draw: 11.6) {
                XCTFail("Charging status is unnecessary without input power")
                return true
            }
            XCTAssertEqual(reading.text, "12W")
            XCTAssertNil(reading.symbol)
        }
    }
    func testSmallPositiveDrawRoundsToZero() {
        let reading = MiniPower(input: nil, draw: 0.2, charging: { nil })
        XCTAssertEqual(reading.text, "0W")
    }
    func testNoUsablePowerShowsDash() {
        let draws: [Double?] = [nil, -1, 0, .nan, .infinity, .greatestFiniteMagnitude]
        for draw in draws {
            var power = MiniPowerAverage()
            XCTAssertTrue(power.update(MiniPower(input: 0, draw: 12, charging: { false }), at: 0))
            XCTAssertTrue(power.update(MiniPower(input: 0, draw: draw, charging: { false }), at: 1))
            XCTAssertEqual(power.displayed?.text, "—")
            XCTAssertNil(power.displayed?.symbol)
            XCTAssertTrue(power.update(MiniPower(input: 0, draw: 9, charging: { false }), at: 2))
            XCTAssertEqual(power.displayed?.text, "9W")
        }
    }
}

class MemoryTextTests: XCTestCase {
    private let gb = 1_073_741_824.0
    private final class RedrawProbe: TextWidget {
        var requestedRedraw = false
        override var needsDisplay: Bool {
            get { super.needsDisplay }
            set {
                if newValue { self.requestedRedraw = true }
                super.needsDisplay = newValue
            }
        }
    }
    func testBinaryGBWithOneDecimal() {
        let samples: [(Double, String)] = [
            (0, "0.0GB"), (9.94, "9.9GB"), (9.96, "10.0GB"), (25.56, "25.6GB"), (36, "36.0GB")
        ]
        for (used, expected) in samples {
            let memory = MemoryText(used: used * self.gb, total: 36 * self.gb, pressure: .normal)
            XCTAssertEqual(memory.text, expected)
            XCTAssertEqual(memory.width, 44)
        }
        XCTAssertEqual(MemoryText(used: 4 * self.gb, total: 8 * self.gb, pressure: .normal).width, 44)
        let large = MemoryText(used: 0, total: 128 * self.gb, pressure: .normal)
        XCTAssertGreaterThan(large.width, 44)
        XCTAssertEqual(large.width, MemoryText(used: 128 * self.gb, total: 128 * self.gb, pressure: .normal).width)
    }
    func testPressurePercentageReservesWidthForHundredPercent() {
        let width = ceil(("100%" as NSString).size(withAttributes: [.font: MemoryText.font]).width)
        let samples: [(Int?, String)] = [(nil, "-"), (0, "0%"), (9, "9%"), (10, "10%"), (100, "100%")]
        for (percentage, expected) in samples {
            let memory = MemoryText(pressurePercentage: percentage, pressure: .normal)
            XCTAssertEqual(memory.text, expected)
            XCTAssertEqual(memory.width, width)
        }
    }
    func testPressureColorsAtSameUsage() {
        let normal = MemoryText(used: 0, total: 36 * self.gb, pressure: .normal)
        XCTAssertEqual(normal.color(isDarkMode: true), .white)
        XCTAssertEqual(normal.color(isDarkMode: false), .black)
        let warning = MemoryText(used: 0, total: 36 * self.gb, pressure: .warning)
        let critical = MemoryText(used: 0, total: 36 * self.gb, pressure: .critical)
        for dark in [true, false] {
            XCTAssertEqual(warning.color(isDarkMode: dark), .systemOrange)
            XCTAssertEqual(critical.color(isDarkMode: dark), .systemRed)
            for usage in [normal, warning, critical] {
                let percentage = MemoryText(pressurePercentage: 50, pressure: usage.pressure)
                XCTAssertEqual(percentage.color(isDarkMode: dark), usage.color(isDarkMode: dark))
            }
        }
    }
    @MainActor
    func testRedrawsForPressureAndRestoresPlainText() {
        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: 64, pixelsHigh: 32, bitsPerSample: 8, samplesPerPixel: 4,
            hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
        ), let context = NSGraphicsContext(bitmapImageRep: bitmap) else { return XCTFail("Cannot create drawing context") }
        let previous = NSGraphicsContext.current
        NSGraphicsContext.current = context
        defer { NSGraphicsContext.current = previous }
        let widget = RedrawProbe(title: "RAM")
        func drainRedraws() {
            let drained = self.expectation(description: "Main queue redraw requests completed")
            DispatchQueue.main.async { drained.fulfill() }
            self.wait(for: [drained], timeout: 2)
        }
        widget.setMemory(used: 25.56 * self.gb, total: 36 * self.gb, pressure: .normal)
        widget.draw(widget.bounds)
        XCTAssertEqual(widget.shadowSize.width, 44)
        drainRedraws()
        widget.requestedRedraw = false
        widget.setMemory(used: 25.61 * self.gb, total: 36 * self.gb, pressure: .normal)
        drainRedraws()
        XCTAssertFalse(widget.requestedRedraw)
        widget.setMemory(used: 25.61 * self.gb, total: 36 * self.gb, pressure: .warning)
        drainRedraws()
        XCTAssertTrue(widget.requestedRedraw)
        widget.requestedRedraw = false
        widget.setValue("25.6GB")
        drainRedraws()
        XCTAssertTrue(widget.requestedRedraw)
        widget.draw(widget.bounds)
        let plain = TextWidget(title: "RAM")
        plain.setValue("25.6GB")
        plain.draw(plain.bounds)
        XCTAssertEqual(widget.shadowSize.width, plain.shadowSize.width)
    }
}

class StorePresetTests: XCTestCase {
    private let bundleId = "eu.exelban.Stats"
    private let preset: [String: Any] = ["setupProcess": true, "update-interval": "Never"]
    func testSeedsFreshProfileAndPreservesSystemPreferences() throws {
        let system = ["NSWindow Frame Settings": "frame", "AppleLocale": "en_US"]
        for existing: [String: String] in [[:], system] {
            let domain = try XCTUnwrap(Store.firstLaunchDomain(bundleId: self.bundleId, existing: existing, preset: self.preset))
            XCTAssertEqual(domain["setupProcess"] as? Bool, true)
            XCTAssertEqual(domain["update-interval"] as? String, "Never")
            for (key, value) in existing {
                XCTAssertEqual(domain[key] as? String, value)
            }
        }
    }
    func testSkipsPartialAndPreviouslySeededProfiles() {
        XCTAssertNil(Store.firstLaunchDomain(bundleId: self.bundleId, existing: ["CPU_state": false], preset: self.preset))
        XCTAssertNil(Store.firstLaunchDomain(bundleId: self.bundleId, existing: ["setupProcess": true], preset: self.preset))
    }
    func testRequiresMainAppAndBundledPreset() {
        XCTAssertNil(Store.firstLaunchDomain(bundleId: "eu.exelban.Stats.helper", existing: [:], preset: self.preset))
        XCTAssertNil(Store.firstLaunchDomain(bundleId: self.bundleId, existing: [:], preset: nil))
    }
}
