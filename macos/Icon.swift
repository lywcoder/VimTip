import AppKit
import Foundation
let output = CommandLine.arguments[1]
let source = NSImage(contentsOfFile: CommandLine.arguments[2])
for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let pixels = points * scale
        let size = CGFloat(pixels)
        let rep = NSBitmapImageRep(bitmapDataPlanes:nil, pixelsWide:pixels, pixelsHigh:pixels,
            bitsPerSample:8, samplesPerPixel:4, hasAlpha:true, isPlanar:false, colorSpaceName:.deviceRGB,
            bytesPerRow:0, bitsPerPixel:0)!
        let context = NSGraphicsContext(bitmapImageRep:rep)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = context
        context.imageInterpolation = .high
        let bounds = NSRect(x:0,y:0,width:size,height:size)
        if let source = source {
            source.draw(in:bounds)
        } else {
            NSColor(srgbRed:0.08,green:0.39,blue:0.27,alpha:1).setFill()
            let shape = NSBezierPath(roundedRect:bounds.insetBy(dx:size*0.035,dy:size*0.035),
                xRadius:size*0.19,yRadius:size*0.19)
            shape.fill()
            let letter = NSBezierPath()
            for (index, xy) in [(0.18,0.73),(0.34,0.73),(0.50,0.38),(0.67,0.73),
                    (0.82,0.73),(0.57,0.22),(0.43,0.22)].enumerated() {
                let pt=NSPoint(x:size*xy.0,y:size*xy.1)
                if index==0 { letter.move(to:pt) } else { letter.line(to:pt) }
            }
            letter.close(); NSColor.white.setFill(); letter.fill()
        }
        NSGraphicsContext.restoreGraphicsState()
        let suffix = scale==2 ? "@2x" : ""
        let url=URL(fileURLWithPath:output).appendingPathComponent("icon_\(points)x\(points)\(suffix).png")
        try rep.representation(using:.png,properties:[:])!.write(to:url)
    }
}
