import Foundation

/// Composes only the active syllable. Validate it against the current text before replacing anything.
struct Hangul {
    struct Edit: Equatable {
        var erase: Bool
        var insert: String
    }
    static let initials = Array("ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ")
    static let vowels = Array("ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ")
    static let finals = Array(" ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ")
    static let pairs: [String:Character] = [
        "ㅗㅏ":"ㅘ","ㅗㅐ":"ㅙ","ㅗㅣ":"ㅚ","ㅜㅓ":"ㅝ","ㅜㅔ":"ㅞ","ㅜㅣ":"ㅟ","ㅡㅣ":"ㅢ",
        "ㄱㅅ":"ㄳ","ㄴㅈ":"ㄵ","ㄴㅎ":"ㄶ","ㄹㄱ":"ㄺ","ㄹㅁ":"ㄻ","ㄹㅂ":"ㄼ","ㄹㅅ":"ㄽ",
        "ㄹㅌ":"ㄾ","ㄹㅍ":"ㄿ","ㄹㅎ":"ㅀ","ㅂㅅ":"ㅄ"
    ]
    static let splits = Dictionary(uniqueKeysWithValues:pairs.map { ($0.value, Array($0.key)) })
    private(set) var active: Character?
    mutating func commit() { active = nil }

    static func syllable(_ l: Int, _ v: Int, _ t: Int = 0) -> Character {
        Character(UnicodeScalar(0xAC00 + (l * 21 + v) * 28 + t)!)
    }

    private func parts(_ c: Character) -> (Int,Int,Int)? {
        guard c.unicodeScalars.count == 1, let value = c.unicodeScalars.first?.value,
              (0xAC00...0xD7A3).contains(value) else { return nil }
        let offset = Int(value) - 0xAC00
        return (offset / 588, offset / 28 % 21, offset % 28)
    }

    mutating func input(_ key: Character, after previous: Character?) -> Edit {
        let vowel = Self.vowels.firstIndex(of:key)
        guard vowel != nil || Self.initials.contains(key) else {
            commit()
            return Edit(erase:false, insert:String(key))
        }
        func join(_ c: Character) -> Character? { Self.pairs[String([c,key])] }
        guard let current = active, current == previous else { return start(key) }
        if let (l,v,t) = parts(current) {
            if let newV = vowel {
                if t == 0, let merged = join(Self.vowels[v]), let index = Self.vowels.firstIndex(of:merged) {
                    return replace(Self.syllable(l,index))
                }
                if t > 0 {
                    let split = Self.splits[Self.finals[t]] ?? [Self.finals[t]]
                    let retained = split.count == 2 ? Self.finals.firstIndex(of:split[0])! : 0
                    let nextL = Self.initials.firstIndex(of:split.last!)!
                    return replace(Self.syllable(nextL,newV),prefix:String(Self.syllable(l,v,retained)))
                }
            } else if t == 0, let newT = Self.finals.firstIndex(of:key) {
                return replace(Self.syllable(l,v,newT))
            } else if t != 0, let merged = join(Self.finals[t]), let index = Self.finals.firstIndex(of:merged) {
                return replace(Self.syllable(l,v,index))
            }
        } else if let newV = vowel, let l = Self.initials.firstIndex(of:current) {
            return replace(Self.syllable(l,newV))
        } else if vowel != nil, let merged = join(current) {
            return replace(merged)
        }
        return start(key)
    }
    mutating func backspace(after previous: Character?) -> Edit {
        if let c = active, c == previous {
            if let (l,v,t) = parts(c) {
                if t > 0 {
                    let remaining = Self.splits[Self.finals[t]].flatMap { Self.finals.firstIndex(of:$0[0]) } ?? 0
                    return replace(Self.syllable(l,v,remaining))
                }
                if let split = Self.splits[Self.vowels[v]] {
                    return replace(Self.syllable(l,Self.vowels.firstIndex(of:split[0])!))
                }
                return replace(Self.initials[l])
            }
            if let split = Self.splits[c] { return replace(split[0]) }
        }
        commit()
        return Edit(erase:true, insert:"")
    }
    private mutating func start(_ c: Character) -> Edit {
        active = c
        return Edit(erase:false,insert:String(c))
    }
    private mutating func replace(_ c: Character, prefix: String = "") -> Edit {
        active = c
        return Edit(erase:true,insert:prefix+String(c))
    }
}
