import Foundation

@main struct EngineChecks {
 @MainActor static func main() async {
    var checks = 0
    func expect(_ condition: Bool, _ reason: String) {
        precondition(condition, reason)
        checks += 1
    }
    func type(_ raw: String) -> String {
        var buffer = ""
        var h = Hangul()
        for c in raw {
            let edit = c == "<" ? h.backspace(after:buffer.last) : h.input(c,after:buffer.last)
            if edit.erase && !buffer.isEmpty { buffer.removeLast() }
            buffer += edit.insert
        }
        return buffer
    }
    for (raw,expected) in [("ㅆㅓㅁㅋㅣㅂㅗㄷㅡ","썸키보드"),("ㅇㅏㄴㄴㅕㅇㅎㅏㅅㅔㅇㅛ","안녕하세요"),
                           ("ㅇㅣㄹㄱㅇㅓ","읽어"),("ㄱㅏㅂㅅㅣ","갑시"),("ㄱㅏㅂㅅㅇㅣ","값이"),
                           ("ㅇㅗㅐㄴㅈㅣ ㅈㅗㅎㅇㅏ","왠지 좋아"),("ㄱㅗㅏㄴ<<","고"),("ㄷㅏㄹㄱ<","달"),
                           ("ㄲㅗㅊㅇㅣ","꽃이"),("ㅋㅋㅋ","ㅋㅋㅋ"),("ㅎㅏㄴ!ㄱㅡㄹ","한!글"),("❤<","")] {
        expect(type(raw) == expected,raw+" → "+type(raw))
    }
    func keys(_ c: Character) -> String { Hangul.splits[c].map { String($0) } ?? String(c) }
    for l in Hangul.initials.indices {
        for v in Hangul.vowels.indices {
            for t in Hangul.finals.indices {
                let raw = String(Hangul.initials[l])+keys(Hangul.vowels[v])+(t==0 ? "" : keys(Hangul.finals[t]))
                let expected = String(UnicodeScalar(44032+(l*21+v)*28+t)!)
                expect(type(raw) == expected, raw)
                expect(type(raw+"<") == type(String(raw.dropLast())),raw+"<")
            }
        }
    }
    var hangul = Hangul()
    _ = hangul.input("ㅅ",after:nil)
    expect(!hangul.input("ㅏ",after:"x").erase,"cursor moved")
    let chat = Conversation("나: 어제 말한 전시 볼까?\n상대: 금요일 오후는 어때?\n ")
    expect(chat.incoming == "금요일 오후는 어때?" && chat.history == "나: 어제 말한 전시 볼까?", "roles")
    expect(Conversation("[Sam] [오후 3:09] 안녕!").incoming == "안녕!", "Kakao export")
    expect(Conversation("Me: hello\nThem: coffee?").incoming == "coffee?", "English markers")
    expect(Conversation("Me: hello").warning != nil && Conversation("나: 안녕").warning != nil, "outgoing last")
    expect(Conversation("hey\nPlease don't contact me").warning != nil, "no contact")
    expect(Conversation("다시는 연락하지 마").warning != nil, "no contact")
    expect(Conversation("그냥 친구로 지냈으면 좋겠어").declining, "boundary")
    expect(!Conversation("let's just be friends").appropriate(Draft(text:"Give us a chance?", tip:""),polite:false), "pressure")
    expect(Conversation("잘 가").warning == nil && Conversation("").warning != nil, "input")
    expect(String(repeating:"가", count:701).message.count == 600, "length")
    let sample = (1...3).map { Draft(text:"Test 문장 \($0)",tip:"Tip 조언 \($0)") }
    expect(chat.accepts(sample,avoiding:[]), "valid response")
    expect(!chat.accepts(sample,avoiding:[sample[1].text]), "regeneration excludes previous replies")
    expect(!chat.accepts([sample[0],sample[1],sample[0]],avoiding:[]), "duplicate")
    expect(!chat.accepts(Array(sample.prefix(2)),avoiding:[]), "incomplete response")
    expect(!chat.appropriate(Draft(text:"오늘 아침에 일어났어",tip:""),polite:false),"invented time")
    expect(!chat.appropriate(Draft(text:"금요일 3시 괜찮아",tip:""),polite:false),"invented hour")
    expect(chat.appropriate(Draft(text:"금요일 3시 괜찮아",tip:""),polite:false,note:"3시 가능"),"hour supplied by me")
    let original = Choice(tone:.play,stage:.first,polite:true)
    let decoded = try? JSONDecoder().decode(Choice.self,from:JSONEncoder().encode(original))
    expect(decoded?.intent == .natural, "older bookmarks")
    var calls = 0
    let state = Suggestions { msg, choice, note, old in
        calls += 1
        if msg == "old" { try? await Task.sleep(for:.milliseconds(50));return sample }
        if msg == "failed" { throw CoachError.failed }
        expect(msg == Replies.examples[0] && choice == original && note == "Sunday", "model receives context")
        if calls == 2 { expect(old == sample.map(\.text), "avoid old suggestions") }
        return sample
    }
    state.start(Replies.examples[0],original,note:"Sunday")
    expect(state.busy && state.drafts.isEmpty, "no initial templates")
    while state.busy { await Task.yield() }
    expect(state.drafts == sample && calls == 1,"model is default")
    state.generate()
    while state.busy { await Task.yield() }
    state.start("old",original)
    await Task.yield()
    state.start("failed",original)
    while state.busy { await Task.yield() }
    try? await Task.sleep(for:.milliseconds(70))
    expect(state.drafts.isEmpty && state.issue != nil,"failure and cancellation do not leak stale drafts")
    state.reset()
    expect(!state.busy && state.issue == nil && state.drafts.isEmpty,"clear")
    print("PASS \(checks) checks | 11,172 syllables, edits, conversation roles, validation and generation state")
 }
}
