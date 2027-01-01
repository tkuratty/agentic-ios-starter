// Draws the PNG files of the app icon from docs/release/icon. Usage: swift scripts/render-icon.swift
import AppKit

let icons = URL(fileURLWithPath: "docs/release/icon")
let assets = URL(fileURLWithPath: "StarterApp/Assets.xcassets/AppIcon.appiconset")
for name in ["light", "dark", "tinted"] {
  // The App Store refuses an icon with an alpha channel
  guard let image = NSImage(contentsOf: icons.appendingPathComponent("\(name).svg")),
    let space = CGColorSpace(name: CGColorSpace.sRGB),
    let canvas = CGContext(
      data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 0, space: space,
      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
  else { fatalError("could not read \(name).svg") }
  NSGraphicsContext.current = NSGraphicsContext(cgContext: canvas, flipped: false)
  image.draw(in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
  guard let drawn = canvas.makeImage(),
    let png = NSBitmapImageRep(cgImage: drawn).representation(using: .png, properties: [:])
  else { fatalError("could not draw \(name).svg") }
  try png.write(to: assets.appendingPathComponent("\(name).png"))
}
