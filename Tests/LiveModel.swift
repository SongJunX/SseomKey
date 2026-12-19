import Foundation

@main struct LiveModel {
    static func main() async {
        do { try await check() }
        catch {
            print("Live model unavailable or generation failed.", error.localizedDescription)
            exit(1)
        }
    }
    static func check() async throws {
        let chat = "Me: Want to go see the photo exhibit?\nThem: I work Saturday. What about Sunday afternoon?"
        let note = "I can go at 3 pm on Sunday"
        let result = try await OnDevice.generate(message:chat,choice:Choice(goal:.meet),note:note,avoiding:[])
        precondition(Conversation(chat).accepts(result,avoiding:[]))
        for reply in result { print(reply.text, "—", reply.tip) }
        let anchored = result.contains { $0.text.contains("3") || $0.text.lowercased().contains("sunday") }
        precondition(anchored,"Review the suggestions for context loss.")
    }
}
