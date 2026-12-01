import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// 以 1024 × 1024 的坐标绘制「终端工具箱」；不依赖字体或外部素材。
let size = 1024
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                    bytesPerRow: 0, space: space,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!

func color(_ hex: UInt32, alpha: CGFloat = 1) -> CGColor {
    let rgb = [16, 8, 0].map { CGFloat((hex >> $0) & 255) / 255 }
    return CGColor(colorSpace: space, components: rgb + [alpha])!
}

func rounded(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat,
             radius: CGFloat) -> CGPath {
    CGPath(roundedRect: CGRect(x: x, y: y, width: width, height: height),
           cornerWidth: radius, cornerHeight: radius, transform: nil)
}

func fill(_ path: CGPath, _ pigment: CGColor, shadowBlur: CGFloat = 0,
          shadowDrop: CGFloat = 0, shadowOpacity: CGFloat = 0) {
    ctx.saveGState()
    if shadowBlur > 0 {
        ctx.setShadow(offset: CGSize(width: 0, height: -shadowDrop), blur: shadowBlur,
                      color: color(0x030811, alpha: shadowOpacity))
    }
    ctx.setFillColor(pigment)
    ctx.addPath(path)
    ctx.fillPath()
    ctx.restoreGState()
}

func gradient(_ path: CGPath, _ pigments: [CGColor], from: CGPoint, to: CGPoint) {
    ctx.saveGState()
    ctx.addPath(path)
    ctx.clip()
    let ramp = CGGradient(colorsSpace: space, colors: pigments as CFArray, locations: nil)!
    ctx.drawLinearGradient(ramp, start: from, end: to, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    ctx.restoreGState()
}

let canvas = CGPath(rect: CGRect(x: 0, y: 0, width: size, height: size), transform: nil)
gradient(canvas, [color(0x315670), color(0x1D334E), color(0x0D1427)],
         from: CGPoint(x: 100, y: 1040), to: CGPoint(x: 820, y: 30))

// 提手先画轮廓，箱身覆盖下半部分，保持小尺寸下清楚的中空轮廓。
let handle = rounded(388, 622, 248, 164, radius: 61)
ctx.setLineWidth(39)
ctx.setStrokeColor(color(0x90DED8))
ctx.addPath(handle)
ctx.strokePath()

let body = rounded(199, 254, 626, 436, radius: 109)
fill(body, color(0x2C738A), shadowBlur: 62, shadowDrop: 28, shadowOpacity: 0.57)
gradient(body, [color(0xA4F4E2), color(0x68CFC5), color(0x3A9CAB)],
         from: CGPoint(x: 395, y: 716), to: CGPoint(x: 656, y: 218))

// 箱盖的拼缝刻在表面；渐变与内边缘表现哑光金属质感。
ctx.saveGState()
ctx.addPath(body)
ctx.clip()
ctx.setFillColor(color(0xE3FFF5, alpha: 0.17))
ctx.fill(CGRect(x: 199, y: 561, width: 626, height: 129))
ctx.setFillColor(color(0x165665, alpha: 0.42))
ctx.fill(CGRect(x: 199, y: 554, width: 626, height: 8))
ctx.setStrokeColor(color(0xE4FFF6, alpha: 0.46))
ctx.setLineWidth(6)
ctx.addPath(body)
ctx.strokePath()
ctx.restoreGState()

// 用实线绘制终端提示符 >_，不依赖字体渲染。
ctx.setStrokeColor(color(0x102D40))
ctx.setLineCap(.round)
ctx.setLineJoin(.round)
ctx.setLineWidth(43)
ctx.move(to: CGPoint(x: 384, y: 497))
ctx.addLine(to: CGPoint(x: 470, y: 432))
ctx.addLine(to: CGPoint(x: 384, y: 367))
ctx.move(to: CGPoint(x: 543, y: 367))
ctx.addLine(to: CGPoint(x: 635, y: 367))
ctx.strokePath()

guard CommandLine.arguments.count == 2,
      let image = ctx.makeImage(),
      let output = CGImageDestinationCreateWithURL(URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL,
                                                   UTType.png.identifier as CFString, 1, nil) else {
    fatalError("用法：draw-square <1024×1024 PNG 输出路径>")
}
CGImageDestinationAddImage(output, image, nil)
guard CGImageDestinationFinalize(output) else { fatalError("写入方形主图失败") }
