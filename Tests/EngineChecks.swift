import Foundation

@main struct EngineChecks {
 static func main() {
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
    for topic in Replies.topics + [Replies.general] {
        for tone in Tone.allCases {
            for stage in Stage.allCases {
                for polite in [true,false] {
                    for round in 0...2 {
                        let set = topic.options(Choice(tone:tone,stage:stage,polite:polite),round:round)
                        expect(set.count == 3 && Set(set).count == 3 && set.allSatisfy { $0.count < 75 && !$0.isEmpty },"duplicate or long")
                    }
                }
            }
        }
    }
    for m in ["please stop", "I need space", "I’m not interested", "leave me alone", "I am upset", "I don’t want to", "I had a hard day"] {
        expect(Replies.topic(m).sensitive,m)
    }
    expect(Replies.topic(Replies.examples[0]).options(Choice(),round:0)[0].contains("trying a little harder"),"jealousy")
    expect(Replies.topic("free this weekend?").options(Choice(),round:0)[0].contains("hoping"),"weekend")
    expect(String(repeating:"가",count:701).message.count == 600,"limit")
    print("PASS \(checks) checks | 11,172 syllables, edits, contexts and reply sets")
 }
}
