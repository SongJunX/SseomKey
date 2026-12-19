import Foundation

enum Tone: String, CaseIterable, Identifiable, Codable {
    case warm = "Warm", flirt = "Flirty", play = "Playful", calm = "Direct"
    var id: Self { self }
    var asset: String {
        switch self { case .warm: "Warm"; case .flirt: "Flirt"; case .play: "Play"; case .calm: "Calm" }
    }
    var icon: String {
        switch self { case .warm: "sun.max.fill"; case .flirt: "heart.fill"; case .play: "face.smiling"; case .calm: "leaf.fill" }
    }
}
enum Stage: String, CaseIterable, Identifiable, Codable {
    case first = "Just met", dating = "Talking", couple = "Together"
    var id: Self { self }
}

enum Goal: String, CaseIterable, Identifiable, Codable {
    case natural = "Go with the flow", interested = "Show interest", meet = "Ask out"
    case listen = "Listen", decline = "Say no"
    var id: Self { self }
}

struct Choice: Equatable, Codable {
    var tone: Tone = .warm
    var stage: Stage = .dating
    var polite = false
    var goal: Goal? // Older bookmarks have no goal.
    var intent: Goal { goal ?? .natural }
    var speech: String { polite ? "Polished" : "Casual" }
}

extension String {
    var clean: String { trimmingCharacters(in: .whitespacesAndNewlines) }
    var compact: String { lowercased().filter { $0.isLetter || $0.isNumber } }
    var message: String { String(clean.suffix(600)).clean }
}

enum Replies {
    static let examples = [
        "Me: I lost track of time in that bookstore.\nThem: I liked the company more than the books 😉",
        "Are you always this sweet or am I special?",
        "I had a really nice time tonight :)",
        "Free this weekend? We should get coffee.",
        "Today was rough. Can we talk?",
        "This song made me think of you."
    ]
}

struct Draft: Equatable, Sendable {
    let text: String
    let tip: String
}

struct Conversation {
    let history: String
    let incoming: String
    let outgoingLast: Bool

    init(_ text: String) {
        let rows = text.message.split(whereSeparator: \.isNewline).map { String($0).clean }.filter { !$0.isEmpty }
        let last = rows.last ?? ""
        history = rows.dropLast().joined(separator: "\n")
        outgoingLast = last.range(of: #"(?i)^(?:(?:나|내가|본인|me|you sent|sent)\s*[:：]|\[(?:나|me)\])"#, options: .regularExpression) != nil
        incoming = last.replacingOccurrences(
            of: #"(?i)^(?:(?:상대(?:방)?|그녀|그|them|they|her|him|received)\s*[:：]|\[[^\]]+\](?:\s*\[[^\]]+\])?)\s*"#,
            with: "", options: .regularExpression).clean
    }

    var warning: String? {
        if outgoingLast || incoming.isEmpty {
            return "End with their message. Label earlier turns with Me and Them."
        }
        let stops = ["연락하지마", "연락하지말아", "연락그만해", "다시는연락하지", "답장하지마",
                     "stoptextingme", "dontcontactme", "donotcontactme", "leavemealone", "donttextmeagain"]
        if stops.contains(where: incoming.compact.contains) {
            return "They may be asking for space. If they asked you to stop contacting them, respect that and don’t reply."
        }
        return nil
    }

    var declining: Bool {
        let signals = ["친구로지내", "친구로지냈", "친구로지낼", "친구로만", "친구로남", "그만만나", "부담스러", "부담돼", "만나기싫",
                       "마음이없", "관심없", "헤어지", "justfriends", "justbefriends", "stayfriends", "asafriend", "notinterested",
                       "notreadytodate", "dontwanttodate", "letsbreakup", "needspace"]
        return signals.contains(where: incoming.compact.contains)
    }

    func appropriate(_ draft: Draft, polite: Bool, note: String = "") -> Bool {
        let facts = (history + " " + incoming + " " + note).compact
        if history.isEmpty {
            let sharedPast = ["rememberwhen", "rememberhow", "likelasttime", "lasttimewe", "지난번에우리", "그때우리"]
            if sharedPast.contains(where: { draft.text.compact.contains($0) && !facts.contains($0) }) { return false }
        }
        let dates = ["어제", "그저께", "내일", "모레", "오늘아침", "오늘밤", "어젯밤", "일요일", "월요일", "화요일",
                     "수요일", "목요일", "금요일", "토요일", "다음주", "이번주말", "yesterday", "tomorrow", "thismorning",
                     "lastnight", "thisweekend", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"]
        let output = draft.text.compact
        if dates.contains(where: { output.contains($0) && !facts.contains($0) }) { return false }
        let time = #"(?i)(?<![0-9])\d{1,2}(?::\d\d)?\s*(?:시|분|월|일|[ap]\.?m\.?)"#
        guard let timePattern = try? NSRegularExpression(pattern:time) else { return false }
        let range = NSRange(draft.text.startIndex..., in: draft.text)
        for match in timePattern.matches(in:draft.text, range:range) {
            guard let part = Range(match.range, in:draft.text),
                  facts.contains(String(draft.text[part]).compact) else { return false }
        }
        if declining {
            let pressure = ["하지만", "그래도우리", "근데", "가까워", "기회", "한번만", "만나자", "다시생각",
                            "giveusachance", "changeyourmind", "areyousure", "morethanfriends"]
            if draft.text.contains("?") || pressure.contains(where: draft.text.compact.contains) { return false }
        }
        return true
    }

    func valid(_ draft: Draft, avoiding: [String]) -> Bool {
        let key = draft.text.compact
        guard key != incoming.compact, !avoiding.contains(where: { $0.compact == key }) else { return false }
        return [draft.text, draft.tip].allSatisfy { value in
            !value.compact.isEmpty && !value.contains(where: \.isNewline) &&
            value.range(of: "[a-zA-Z]", options: .regularExpression) != nil &&
            !value.lowercased().contains("http") && !value.contains("://")
        } && draft.text.count <= 145 && draft.tip.count <= 160 && key != draft.tip.compact
    }

    func accepts(_ drafts: [Draft], avoiding: [String]) -> Bool {
        drafts.count == 3 && Set(drafts.map { $0.text.compact }).count == 3 &&
            drafts.allSatisfy { valid($0, avoiding: avoiding) }
    }
}
