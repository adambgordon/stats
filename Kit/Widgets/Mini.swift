//
//  Mini.swift
//  Kit
//
//  Created by Serhiy Mytrovtsiy on 10/04/2020.
//  Using Swift 5.0.
//  Running on macOS 10.15.
//
//  Copyright © 2020 Serhiy Mytrovtsiy. All rights reserved.
//

import Cocoa

struct MiniPower {
    fileprivate var watts: Double?
    let symbol: String?
    var text: String {
        guard let watts = self.watts, let rounded = Int(exactly: watts.rounded()) else { return "—" }
        return "\(rounded)W"
    }
    init(input: Double?, draw: Double?, charging: () -> Bool?) {
        if let input, let watts = Int(exactly: input.rounded()), watts > 0 {
            self.watts = input
            self.symbol = charging() == true ? "bolt.fill" : "powerplug.portrait.fill"
        } else {
            if let draw, draw > 0, Int(exactly: draw.rounded()) != nil {
                self.watts = draw
            }
            self.symbol = nil
        }
    }
}

struct MiniPowerAverage {
    private(set) var displayed: MiniPower?
    private var lastSample: TimeInterval = 0
    private var windowStart: TimeInterval = 0
    private var total: Double = 0
    private var count = 0
    mutating func update(_ sample: MiniPower, at time: TimeInterval) -> Bool {
        let gap = time - self.lastSample
        self.lastSample = time
        var next = sample
        if let current = self.displayed, current.symbol == sample.symbol, current.watts != nil,
           let watts = sample.watts, (0..<3).contains(gap) {
            self.total += watts
            self.count += 1
            // Repeater allows 200 ms of leeway, so consecutive three-second ticks can be 2.8 s apart.
            guard time >= self.windowStart + 2.8 else { return false }
            next.watts = self.total / Double(self.count)
        }
        self.windowStart = time
        self.total = 0
        self.count = 0
        guard self.displayed?.symbol != next.symbol || self.displayed?.text != next.text else { return false }
        self.displayed = next
        return true
    }
}

public class Mini: WidgetWrapper {
    private var labelState: Bool = true
    private var colorState: SColor = .monochrome
    private var alignmentState: String = "left"
    
    private var colors: [SColor] = SColor.allCases
    
    private var _value: Double = 0
    private var power = MiniPowerAverage()
    private var _pressureLevel: RAMPressure = .normal
    private var _colorZones: colorZones = (0.6, 0.8)
    private var _suffix: String = "%"
    
    private var defaultLabel: String
    private var _label: String
    
    private var width: CGFloat {
        (self.labelState ? 31 : 36) + (2*Constants.Widget.margin.x)
    }
    
    private var alignment: NSTextAlignment {
        if let alignmentPair = Alignments.first(where: { $0.key == self.alignmentState }) {
            return alignmentPair.additional as? NSTextAlignment ?? .left
        }
        return .left
    }
    
    public init(title: String, config: NSDictionary?, preview: Bool = false) {
        var widgetTitle: String = title
        if config != nil {
            var configuration = config!
            
            if preview {
                if let previewConfig = config!["Preview"] as? NSDictionary {
                    configuration = previewConfig
                    if let value = configuration["Value"] as? String {
                        self._value = Double(value) ?? 0
                    }
                }
            }
            
            if let titleFromConfig = configuration["Title"] as? String {
                widgetTitle = titleFromConfig
            }
            if let label = configuration["Label"] as? Bool {
                self.labelState = label
            }
            if let unsupportedColors = configuration["Unsupported colors"] as? [String] {
                self.colors = self.colors.filter{ !unsupportedColors.contains($0.key) }
            }
            if let color = configuration["Color"] as? String {
                if let defaultColor = self.colors.first(where: { $0.key == color }) {
                    self.colorState = defaultColor
                }
            }
        }
        
        self.defaultLabel = widgetTitle
        self._label = widgetTitle
        super.init(.mini, title: widgetTitle, frame: CGRect(
            x: 0,
            y: Constants.Widget.margin.y,
            width: Constants.Widget.width + (2*Constants.Widget.margin.x),
            height: Constants.Widget.height - (2*Constants.Widget.margin.y)
        ))
        
        self.canDrawConcurrently = true
        
        if !preview {
            self.colorState = SColor.fromString(Store.shared.string(key: "\(self.title)_\(self.type.rawValue)_color", defaultValue: self.colorState.key))
            self.labelState = Store.shared.bool(key: "\(self.title)_\(self.type.rawValue)_label", defaultValue: self.labelState)
            self.alignmentState = Store.shared.string(key: "\(self.title)_\(self.type.rawValue)_alignment", defaultValue: self.alignmentState)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    public override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        
        var value: Double = 0
        var pressureLevel: RAMPressure = .normal
        var colorZones: colorZones = (0.6, 0.8)
        var label: String = ""
        var suffix: String = ""
        var power: MiniPower?
        self.queue.sync {
            power = self.power.displayed
            value = self._value
            pressureLevel = self._pressureLevel
            colorZones = self._colorZones
            label = self._label
            suffix = self._suffix
        }
        
        if let power {
            self.drawPower(power)
            return
        }
        let valueSize: CGFloat = self.labelState ? 12 : 14
        var origin: CGPoint = CGPoint(x: Constants.Widget.margin.x, y: (Constants.Widget.height-valueSize)/2)
        let style = NSMutableParagraphStyle()
        style.alignment = self.labelState ? self.alignment : .center
        
        if self.labelState {
            let style = NSMutableParagraphStyle()
            style.alignment = self.alignment
            
            let stringAttributes = [
                NSAttributedString.Key.font: NSFont.systemFont(ofSize: 7, weight: .light),
                NSAttributedString.Key.foregroundColor: self.isDarkMode ? NSColor.white : NSColor.textColor,
                NSAttributedString.Key.paragraphStyle: style
            ]
            let rect = CGRect(x: origin.x, y: 12, width: self.width - (Constants.Widget.margin.x*2), height: 7)
            let str = NSAttributedString.init(string: label, attributes: stringAttributes)
            str.draw(with: rect)
            
            origin.y = 1
        }
        
        var color: NSColor = .controlAccentColor
        switch self.colorState {
        case .systemAccent: color = .controlAccentColor
        case .utilization: color = value.usageColor(zones: colorZones, reversed: self.title == "BAT")
        case .pressure:
            let healthyColor: NSColor = self.isDarkMode ? .white : NSColor(white: 107 / 255, alpha: 1)
            color = self.title == "RAM" && pressureLevel == .normal ? healthyColor : pressureLevel.pressureColor()
        case .monochrome: color = (self.isDarkMode ? NSColor.white : NSColor.black)
        default: color = self.colorState.additional as? NSColor ?? .controlAccentColor
        }
        
        let stringAttributes = [
            NSAttributedString.Key.font: NSFont.systemFont(ofSize: valueSize, weight: .regular),
            NSAttributedString.Key.foregroundColor: color,
            NSAttributedString.Key.paragraphStyle: style
        ]
        let rect = CGRect(x: origin.x, y: origin.y, width: self.width - (Constants.Widget.margin.x*2), height: valueSize+1)
        let str = NSAttributedString.init(string: "\(Int(value.rounded(toPlaces: 2) * 100))\(suffix)", attributes: stringAttributes)
        str.draw(with: rect)
        
        self.setWidth(self.width)
    }
    
    public func setValue(_ newValue: Double) {
        let updated = self.queue.sync { () -> Bool in
            guard self._value != newValue || self.power.displayed != nil else { return false }
            self.power = MiniPowerAverage()
            self._value = newValue
            return true
        }
        guard updated else { return }
        DispatchQueue.main.async(execute: {
            self.needsDisplay = true
        })
    }
    
    public func setPressure(_ newPressureLevel: RAMPressure) {
        let updated = self.queue.sync { () -> Bool in
            guard self._pressureLevel != newPressureLevel else { return false }
            self._pressureLevel = newPressureLevel
            return true
        }
        guard updated else { return }
        DispatchQueue.main.async(execute: {
            self.needsDisplay = true
        })
    }
    
    public func setTitle(_ newTitle: String?) {
        var title = self.defaultLabel
        if let new = newTitle {
            title = new
        }
        let updated = self.queue.sync { () -> Bool in
            guard self._label != title else { return false }
            self._label = title
            return true
        }
        guard updated else { return }
        DispatchQueue.main.async(execute: {
            self.needsDisplay = true
        })
    }
    
    public func setColorZones(_ newColorZones: colorZones) {
        let updated = self.queue.sync { () -> Bool in
            guard self._colorZones != newColorZones else { return false }
            self._colorZones = newColorZones
            return true
        }
        guard updated else { return }
        DispatchQueue.main.async(execute: {
            self.needsDisplay = true
        })
    }
    
    public func setSuffix(_ newSuffix: String) {
        let updated = self.queue.sync { () -> Bool in
            guard self._suffix != newSuffix else { return false }
            self._suffix = newSuffix
            return true
        }
        guard updated else { return }
        DispatchQueue.main.async(execute: {
            self.needsDisplay = true
        })
    }
    
    // MARK: - Settings
    
    public override func settings() -> NSView {
        let view = SettingsContainerView()
        
        view.addArrangedSubview(PreferencesSection([
            PreferencesRow(localizedString("Label"), component: self.switchView(
                action: #selector(self.toggleLabel),
                state: self.labelState
            )),
            PreferencesRow(localizedString("Color"), component: self.colorSelectView(
                action: #selector(self.toggleColor),
                items: self.colors,
                selected: self.colorState.key
            )),
            PreferencesRow(localizedString("Alignment"), component: self.selectView(
                action: #selector(self.toggleAlignment),
                items: Alignments,
                selected: self.alignmentState
            ))
        ]))
        
        return view
    }
    
    @objc private func toggleColor(_ sender: NSMenuItem) {
        guard let key = sender.representedObject as? String else { return }
        self.colorState = SColor.fromString(key, defaultValue: self.colorState)
        Store.shared.set(key: "\(self.title)_\(self.type.rawValue)_color", value: self.colorState.key)
        self.display()
    }
    
    @objc private func toggleLabel(_ sender: NSControl) {
        self.labelState = controlState(sender)
        Store.shared.set(key: "\(self.title)_\(self.type.rawValue)_label", value: self.labelState)
        self.display()
    }
    
    @objc private func toggleAlignment(_ sender: NSMenuItem) {
        guard let key = sender.representedObject as? String else { return }
        if let newAlignment = Alignments.first(where: { $0.key == key }) {
            self.alignmentState = newAlignment.key
        }
        Store.shared.set(key: "\(self.title)_\(self.type.rawValue)_alignment", value: key)
        self.display()
    }
}

extension Mini {
    public func setPower(input: Double?, draw: Double?, charging: () -> Bool?) {
        let power = MiniPower(input: input, draw: draw, charging: charging)
        let updated = self.queue.sync {
            self.power.update(power, at: Date.timeIntervalSinceReferenceDate)
        }
        guard updated else { return }
        DispatchQueue.main.async {
            self.needsDisplay = true
        }
    }
    private func drawPower(_ power: MiniPower) {
        let width: CGFloat = 47
        let color: NSColor = self.isDarkMode ? .white : .black
        let text = NSAttributedString(string: power.text, attributes: [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .regular),
            .foregroundColor: color
        ])
        let size = text.size()
        let x = width - size.width
        let right = floor(x) - Constants.Widget.spacing
        if let symbol = power.symbol {
            let config = NSImage.SymbolConfiguration(pointSize: 10, weight: .regular)
                .applying(NSImage.SymbolConfiguration(paletteColors: [color]))
            if let image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)?.withSymbolConfiguration(config) {
                image.isTemplate = false
                image.draw(in: NSRect(x: right - image.size.width, y: self.bounds.midY - image.size.height / 2, width: image.size.width, height: image.size.height))
            } else if symbol == "powerplug.portrait.fill" {
                self.drawPlug(right: right, color: color)
            }
        } else if power.watts != nil {
            self.drawBattery(right: right, color: color)
        }
        text.draw(at: CGPoint(x: x, y: self.bounds.midY - size.height / 2))
        self.setWidth(width)
    }
    private func drawBattery(right: CGFloat, color: NSColor) {
        let y = self.bounds.midY
        color.setFill()
        NSBezierPath(roundedRect: NSRect(x: right - 6, y: y - 6, width: 5, height: 10.5), xRadius: 1, yRadius: 1).fill()
        NSBezierPath(roundedRect: NSRect(x: right - 4.5, y: y + 4, width: 2, height: 2), xRadius: 0.35, yRadius: 0.35).fill()
    }
    private func drawPlug(right: CGFloat, color: NSColor) {
        let y = self.bounds.midY
        color.setFill()
        NSBezierPath(roundedRect: NSRect(x: right - 8, y: y - 3, width: 8, height: 5), xRadius: 1.5, yRadius: 1.5).fill()
        NSRect(x: right - 6.5, y: y + 1, width: 1.5, height: 4).fill()
        NSRect(x: right - 3, y: y + 1, width: 1.5, height: 4).fill()
        NSRect(x: right - 5, y: y - 5, width: 2, height: 3).fill()
    }
}
