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

struct Choice: Equatable, Codable {
    var tone: Tone = .flirt
    var stage: Stage = .dating
    var polite = false
    var speech: String { polite ? "Polished" : "Casual" }
}
extension String {
    var clean: String { trimmingCharacters(in: .whitespacesAndNewlines) }
    var compact: String { lowercased().filter { !"’'".contains($0) }.split { !$0.isLetter && !$0.isNumber }.joined(separator:" ") }
    var message: String { String(suffix(600)).clean }
}

struct Topic {
    let triggers: [String]
    private let pairs: [[String]]
    let sensitive: Bool
    init(_ terms: String, _ responses: String, safe: Bool = false) {
        triggers = terms.components(separatedBy: " ").filter { !$0.isEmpty }
        pairs = responses.components(separatedBy: "/").map { line in
            let casual = line.hasSuffix(".") ? String(line.dropLast()).lowercased() : line.lowercased()
            return [casual,line]
        }
        sensitive = safe
        precondition(pairs.count == 7 && pairs.allSatisfy { $0.count == 2 && !$0.contains("") })
    }
    func match(_ text: String) -> Bool { triggers.contains { (" " + text + " ").contains(" " + $0.replacingOccurrences(of:"_",with:" ") + " ") } }
    // Four tones and three relationship-specific continuations. Each is a standalone reply.
    func options(_ choice: Choice, round: Int) -> [String] {
        let tone = Tone.allCases.firstIndex(of: choice.tone)!
        let stage = Stage.allCases.firstIndex(of: choice.stage)!
        let rows = pairs.map { $0[choice.polite ? 1 : 0] }
        let supporting = [3,0,2,1].filter { $0 != tone && !(choice.stage == .first && $0 == 1) }
        let r = (round % 3 + 3) % 3
        let index = supporting[r % supporting.count]
        var ids = [tone,4+stage,index]
        if r == 1 { ids = [4+stage,index,supporting[(r+1) % supporting.count]] }
        if r == 2 { ids = [index,tone,supporting[(r+1) % supporting.count]] }
        return ids.map { rows[$0] }
    }
}

enum Replies {
    static let examples = [
        "Are you always this sweet or am I special?",
        "I had a really nice time tonight :)",
        "Free this weekend? We should get coffee.",
        "Today was rough. Can we talk?",
        "This song made me think of you."
    ]
    static func topic(_ message: String) -> Topic {
        let lines = message.message.split(whereSeparator: \.isNewline).map { String($0).compact }
        let last = lines.last ?? ""
        if let hit = topics.first(where: { $0.match(last) }) { return hit }
        if let previous = lines.dropLast().last, last.count < 6,
           let hit = topics.first(where: { $0.match(previous) }) { return hit }
        return general
    }

    static let topics: [Topic] = [
        Topic("kill_myself end_my_life suicidal want_to_die hurt_myself",
              "Are you somewhere safe right now?/I’m listening. Can someone stay with you?/Can we get someone you trust to come over?/Are you in immediate danger?/Thank you for telling me. Who can be with you right now?/Can I call you and help you find support?/I’m here with you. Can we call for help together?",safe:true),
        Topic("stop leave_me_alone dont_text dont_call not_interested no_thanks need_space need_some_space uncomfortable not_ready just_friends no_more break_up not_feeling_it dont_want_to",
              "Thanks for telling me. I’ll respect that./I hear you. No need to explain./Got it. I won’t push./Understood. I’ll leave it there./Thanks for being clear with me./I appreciate the honesty. Take care./I’ll give you space. No need to reply.", safe:true),
        Topic("passed_away funeral died grief lost_my",
              "I’m so sorry. You don’t need to reply./I’m thinking of you and your family./I wish I knew what to say. I’m here to listen./I’m sorry for your loss./Thank you for telling me. Take all the time you need./Would some quiet company help today?/Can I take anything off your plate this week?",safe:true),
        Topic("hurt mad upset angry disappointed ignored ghosted ghosting never_reply",
              "I want to understand. What hurt the most?/I care about us. Can we talk when you’re ready?/I think I missed something important. I’m listening./Thanks for telling me. I want to hear you out./I appreciate you saying that. Tell me more if you want./Can we talk this through without rushing it?/Let’s figure out what we both need next time.",safe:true),
        Topic("sick ill hospital fever headache not_feeling_well pain",
              "How are you feeling now? Hope you can rest./Wish I could bring you some soup./Today sounds like a blanket and comfort show day./Take it easy. No need to reply./Hope you feel better soon./Want me to check in later?/Can I drop off dinner or anything you need?",safe:true),
        Topic("hard_day rough bad_day tired exhausted sad lonely awful stressed stressful overwhelmed anxious depressed drained struggling lost_my_job",
              "That sounds like a lot. Want to tell me about it?/I wish I could sit next to you right now./Want a distraction or a listening ear? I can do either./Do you want to talk about it?/I’m sorry it’s been tough. No pressure to explain./I’ve got time if a quick call would help./Want me to come over and just sit with you?",safe:true),
        Topic("always_this sweet_to_everyone am_i_special all_the_girls all_the_guys everyone_like_this everyone_like_that do_you_say_that jealous",
              "You make it easy to be sweet./I’ll admit it. I’m trying a little harder with you./You caught me. I was going for subtle./You’re getting special treatment./I like talking to you. It shows, huh?/Guess who I was hoping would notice?/I save the good stuff for you."),
        Topic("miss_you miss_u missed_you thinking_of_you think_of_you thinking_about_you on_my_mind dreamt dream",
              "That made my whole day a little better./Funny, I was just about to text you./So that’s why my ears were burning./I’d like to see you soon./What made you think of me?/I’m smiling at my phone now. Happy?/I miss you too. Can I hear your voice?"),
        Topic("good_night goodnight sleep_tight sleepy bedtime going_to_bed sweet_dreams",
              "Sleep well. I hope tomorrow’s good to you./I like ending the day talking to you./Try not to steal all the blankets in my dreams./Night! Talk tomorrow?/It was nice chatting. Have a good night./One more text, then I’ll actually let you sleep./Wish I could kiss you goodnight."),
        Topic("morning gm sleep_well wake_up woke_up",
              "Good morning! How did you sleep?/I could get used to waking up to your texts./Currently negotiating with my alarm for five more minutes./Morning! What’s on your agenda?/Are you a coffee or a tea person?/Well, now I have a reason to smile this morning./Morning, love. Breakfast together soon?"),
        Topic("last_night good_time great_time amazing_time nice_time had_fun tonight_was enjoyed seeing_you fun_tonight",
              "Me too. I loved how easy it felt to talk to you./I’m already looking forward to the next one./How did we make time go that fast?/Same here. Want to do it again?/I’m glad we got to meet./I was hoping you’d say that. Round two soon?/My favorite part was getting to be with you."),
        Topic("like_me like_you love_you love_me what_are_we feelings_for crush relationship",
              "I’m glad you told me. Can we talk about it?/I keep catching myself waiting for your texts./Give me a second. I’m trying to play it cool./I like you. I’d like to take this slowly./I’d love to get to know you better first./I’d rather tell you in person. When can I see you?/I’m glad it’s us. I want to talk about this properly."),
        Topic("weekend free_tonight free_tomorrow dinner drinks coffee lunch hang_out meet_up go_out date when_are_you_free see_you_again",
              "That sounds lovely. What time works for you?/I was hoping you’d ask. When do I get to see you?/Clearing a very important meeting with my couch for this./I’d like that. Where should we meet?/How about somewhere quiet so we can talk?/You pick the place, I’ll bring the good stories./Let’s make it a date. My turn to plan?"),
        Topic("call talk facetime phone",
              "Of course. When’s a good time for you?/I’d love to hear your voice./Give me a minute to find my good phone voice./Does now work?/How about a quick call to start?/Fair warning, I could talk to you for hours./Let’s catch up properly. Video or voice?"),
        Topic("cute beautiful gorgeous pretty handsome charming funny smile adorable lovely sweet",
              "That means a lot coming from you./Careful, I might start blushing./I’m taking a screenshot for my next bad day./Thank you. I like hearing that./You’re kind to say that./And now I’m grinning at my phone./Still my favorite person to get compliments from."),
        Topic("sorry my_bad apologize late",
              "Thanks for saying that. Everything okay?/I appreciate you making the effort to tell me./I’ll accept a peace offering of snacks./Thanks for letting me know./No worries. Thanks for the heads-up./I’m glad you reached out./Let’s talk about it when we both have a minute."),
        Topic("thanks thank_you appreciate_it thank_u thx",
              "I’m glad I could help./For you? Anytime./I also accept payment in pastries./Of course. Happy to help./Glad it worked out./You can thank me with a coffee sometime./We’re a team, remember?"),
        Topic("home_safe get_home made_it_home you_home",
              "Thanks for checking in. How about you?/I’m still smiling about tonight./The real question is whether we’re doing this again./How was your trip back?/It was good to see you. Hope you got back okay./Can I text you again tomorrow?/Call me when you’re settled in?"),
        Topic("wyd what_are_you_doing up_to busy bored how_are_you hows_your_day hey hi hello whats_up",
              "Hey! How’s your day been so far?/Wondering when I’d hear from you, actually./Trying to come up with a cooler answer than ‘on my phone’./Hey, what’s up?/Tell me one good thing about your day./I was just thinking about texting you./I’ve got a minute. Want to talk?"),
        Topic("haha lol lmao hahaha yep yup okay ok yeah",
              "I wish I could see your face right now./Even that little message made me smile./I’m going to need a full reaction in person./So, what are you up to now?/How’s the rest of your day looking?/Okay, your turn to make me laugh./That’s the exact reaction I was hoping for.")
    ]
    static let general = Topic("",
       "I’d like to hear more about that./That sounds like a conversation I’d like to have in person./Give me a second, I’ve rewritten this text three times./Can you tell me a little more?/I’m curious what made you say that./I wish I could see your expression right now./Can we talk it through later tonight?")
}
