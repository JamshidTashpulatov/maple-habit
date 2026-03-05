import Cocoa

let directoryPath = "/Users/marselkhasanov/Documents/Maple Habit/Maple Habit/Assets.xcassets/AppIcon.appiconset"
let fm = FileManager.default

guard let enumerator = fm.enumerator(atPath: directoryPath) else {
    print("Failed to enumerate directory")
    exit(1)
}

for case let file as String in enumerator {
    guard file.hasSuffix(".png") else { continue }
    let path = (directoryPath as NSString).appendingPathComponent(file)
    guard let image = NSImage(contentsOfFile: path) else {
        print("Failed to load \(file)")
        continue
    }
    
    guard let tiffData = image.tiffRepresentation,
          let bitmapRep = NSBitmapImageRep(data: tiffData) else {
        print("Failed to get representation for \(file)")
        continue
    }
    
    // Create new bitmap without alpha
    guard let newRep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: bitmapRep.pixelsWide,
        pixelsHigh: bitmapRep.pixelsHigh,
        bitsPerSample: 8,
        samplesPerPixel: 3,
        hasAlpha: false,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: bitmapRep.pixelsWide * 3,
        bitsPerPixel: 24
    ) else {
        print("Failed to create new rep for \(file)")
        continue
    }
    
    NSGraphicsContext.saveGraphicsState()
    guard let ctx = NSGraphicsContext(bitmapImageRep: newRep) else {
        print("Failed to get graphics context for \(file)")
        continue
    }
    NSGraphicsContext.current = ctx
    
    NSColor.white.setFill()
    let rect = NSRect(x: 0, y: 0, width: CGFloat(bitmapRep.pixelsWide), height: CGFloat(bitmapRep.pixelsHigh))
    rect.fill()
    
    image.draw(in: rect,
               from: NSZeroRect,
               operation: .sourceOver,
               fraction: 1.0)
               
    NSGraphicsContext.restoreGraphicsState()
    
    if let pngData = newRep.representation(using: .png, properties: [:]) {
        try? pngData.write(to: URL(fileURLWithPath: path))
        print("Processed \(file)")
    } else {
        print("Failed to get png representation for \(file)")
    }
}
