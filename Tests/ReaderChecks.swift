import AppKit

@main struct ReaderChecks {
    static func main() throws {
        let bmp = NSBitmapImageRep(bitmapDataPlanes:nil, pixelsWide:1000, pixelsHigh:800,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
        NSGraphicsContext.saveGraphicsState()
        let ctx = NSGraphicsContext(bitmapImageRep:bmp)!
        NSGraphicsContext.current = ctx
        NSColor.white.setFill()
        NSRect(x:0,y:0,width:1000,height:800).fill()
        let attrs: [NSAttributedString.Key:Any] = [.font:NSFont.systemFont(ofSize:38), .foregroundColor:NSColor.black]
        "How about the exhibit?".draw(at:NSPoint(x:484,y:580),withAttributes:attrs)
        "I work on Saturday.".draw(at:NSPoint(x:65,y:430),withAttributes:attrs)
        "How about Sunday?".draw(at:NSPoint(x:65,y:310),withAttributes:attrs)
        ctx.flushGraphics()
        NSGraphicsContext.restoreGraphicsState()
        let data = bmp.representation(using:.png,properties:[:])!
        var lines = try ChatReader.read(data)
        guard lines.count == 3, ChatReader.transcript(lines).isEmpty else {
            print("Expected three unselected lines, read",lines.map(\.text))
            exit(1)
        }
        lines[0].speaker = .me
        lines[1].speaker = .them
        lines[2].speaker = .them
        let message = ChatReader.transcript(lines)
        print("OCR", message)
        let chat = Conversation(message)
        precondition(chat.history.contains("exhibit") && chat.incoming.contains("Sunday"))
        print("PASS screenshot OCR, explicit speaker selection and turn grouping")
    }
}
