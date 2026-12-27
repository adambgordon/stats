//
//  Text.swift
//  Kit
//
//  Created by Serhiy Mytrovtsiy on 08/09/2024
//  Using Swift 5.0
//  Running on macOS 14.6
//
//  Copyright © 2024 Serhiy Mytrovtsiy. All rights reserved.
//  

import Cocoa

struct MemoryText: Equatable {
    static let font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .regular)
    let text: String
    let pressure: RAMPressure
    private let capacityGB: String?
    private static let percentageWidth = ceil(("100%" as NSString).size(withAttributes: [.font: font]).width)
    init(used: Double, total: Double, pressure: RAMPressure) {
        let bytesPerGB = 1_073_741_824.0
        self.text = String(format: "%.1fGB", used / bytesPerGB)
        self.capacityGB = String(format: "%.1fGB", total / bytesPerGB)
        self.pressure = pressure
    }
    init(pressurePercentage: Int?, pressure: RAMPressure) {
        self.text = pressurePercentage.map { "\($0)%" } ?? "-"
        self.capacityGB = nil
        self.pressure = pressure
    }
    var width: CGFloat {
        guard let capacityGB else { return Self.percentageWidth }
        return max(44, ceil((capacityGB as NSString).size(withAttributes: [.font: Self.font]).width))
    }
    func color(isDarkMode: Bool) -> NSColor {
        guard self.pressure == .normal else { return self.pressure.pressureColor() }
        return isDarkMode ? .white : .black
    }
}

public class TextWidget: WidgetWrapper {
    private enum Content: Equatable {
        case text(String)
        case memory(MemoryText)
    }
    private var content: Content = .text("")
    private static let variableRegex = try? NSRegularExpression(pattern: "(\\$[a-zA-Z0-9_]+)(?:\\.([a-zA-Z0-9_]+))?")
    
    public init(title: String, preview: Bool = false) {
        super.init(.text, title: title, frame: CGRect(
            x: 0,
            y: Constants.Widget.margin.y,
            width: 30 + (2*Constants.Widget.margin.x),
            height: Constants.Widget.height - (2*Constants.Widget.margin.y)
        ))
        
        if preview {
            self.content = .text("Text")
        }
        
        self.canDrawConcurrently = true
    }
    
    required public init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    public override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        
        switch self.queue.sync(execute: { self.content }) {
        case .memory(let memory):
            let width = memory.width
            let text = NSAttributedString(string: memory.text, attributes: [
                .font: MemoryText.font,
                .foregroundColor: memory.color(isDarkMode: self.isDarkMode)
            ])
            let size = text.size()
            text.draw(at: CGPoint(x: width - size.width, y: self.bounds.midY - size.height / 2))
            self.setWidth(width)
        case .text(let value):
            self.drawText(value)
        }
    }
    private func drawText(_ value: String) {
        if value.isEmpty {
            self.setWidth(0)
            return
        }
        
        let valueSize: CGFloat = 12
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        let stringAttributes = [
            NSAttributedString.Key.font: NSFont.systemFont(ofSize: valueSize, weight: .regular),
            NSAttributedString.Key.foregroundColor: NSColor.textColor,
            NSAttributedString.Key.paragraphStyle: style
        ]
        let attributedString = NSAttributedString(string: value, attributes: stringAttributes)
        let size = attributedString.boundingRect(
            with: CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading]
        )
        let width = (size.width+Constants.Widget.margin.x*2).roundedUpToNearestTen()
        let origin: CGPoint = CGPoint(x: Constants.Widget.margin.x, y: ((Constants.Widget.height-valueSize-1)/2))
        let rect = CGRect(x: origin.x, y: origin.y, width: width - (Constants.Widget.margin.x*2), height: valueSize)
        attributedString.draw(with: rect)
        
        self.setWidth(width)
    }
    
    public func setValue(_ newValue: String) {
        self.setContent(.text(newValue))
    }
    public func setMemory(used: Double, total: Double, pressure: RAMPressure) {
        self.setContent(.memory(MemoryText(used: used, total: total, pressure: pressure)))
    }
    public func setMemory(pressurePercentage: Int?, pressure: RAMPressure) {
        self.setContent(.memory(MemoryText(pressurePercentage: pressurePercentage, pressure: pressure)))
    }
    private func setContent(_ content: Content) {
        let updated = self.queue.sync { () -> Bool in
            guard self.content != content else { return false }
            self.content = content
            return true
        }
        guard updated else { return }
        DispatchQueue.main.async(execute: {
            self.needsDisplay = true
        })
    }
    
    static public func parseText(_ raw: String) -> [KeyValue_t] {
        var pairs: [KeyValue_t] = []
        guard let regex = TextWidget.variableRegex else { return pairs }
        let matches = regex.matches(in: raw, range: NSRange(raw.startIndex..., in: raw))
        for match in matches {
            if let keyRange = Range(match.range(at: 1), in: raw) {
                let key = String(raw[keyRange])
                let value: String?
                if match.range(at: 2).location != NSNotFound, let valueRange = Range(match.range(at: 2), in: raw) {
                    value = String(raw[valueRange])
                } else {
                    value = nil
                }
                pairs.append(KeyValue_t(key: key, value: value ?? ""))
            }
        }
        return pairs
    }
}
