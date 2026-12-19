import Foundation
import Vision

struct ChatLine: Identifiable {
    let id = UUID()
    let text: String
    enum Speaker { case skip, me, them }
    var speaker = Speaker.skip
}

enum ChatReader {
    static func read(_ data: Data) throws -> [ChatLine] {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["en-US", "ko-KR"]
        request.usesLanguageCorrection = true
        try VNImageRequestHandler(data: data).perform([request])
        let regions = (request.results ?? []).sorted { $0.boundingBox.maxY > $1.boundingBox.maxY }
        return regions.compactMap { observation in
            guard let text = observation.topCandidates(1).first?.string.clean, !text.isEmpty else { return nil }
            return ChatLine(text:text)
        }
    }

    static func transcript(_ lines: [ChatLine]) -> String {
        var result = [String]()
        var last = ChatLine.Speaker.skip
        for line in lines where line.speaker != .skip {
            let label = line.speaker == .me ? "Me" : "Them"
            if last == line.speaker {
                result[result.count - 1] += " " + line.text
            } else {
                result.append(label + ": " + line.text)
            }
            last = line.speaker
        }
        return result.joined(separator:"\n").message
    }
}
