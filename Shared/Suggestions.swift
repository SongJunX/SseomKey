import SwiftUI

@MainActor final class Suggestions: ObservableObject {
    @Published private(set) var lines: [String] = []
    @Published private(set) var busy = false
    @Published private(set) var source = ""
    @Published private(set) var allowsAI = false
    private var task: Task<Void,Never>?
    private var round = 0
    private var message = ""
    private var choice = Choice()
    private var manual = false

    func start(_ text: String, _ style: Choice) {
        reset()
        guard !text.message.isEmpty else { return }
        message = text.message
        choice = style
        let topic = Replies.topic(message)
        allowsAI = !topic.sensitive && OnDevice.available
        lines = topic.options(style,round:0)
        source = "Built-in"
        manual = topic.triggers.isEmpty
        if manual && allowsAI { generate() }
    }

    func more() {
        cancel()
        round = (round+1)%3
        lines = Replies.topic(message).options(choice, round:round)
        source = "Built-in"
    }
    func generate() {
        guard allowsAI && !busy else { return }
        busy = true
        let input = message, style = choice, old = manual && source != "On-device AI" ? [] : lines
        task = Task { [weak self] in
            let fresh = await OnDevice.generate(message:input,choice:style,avoiding:old)
            guard !Task.isCancelled, let self else { return }
            if let fresh {
                self.lines = fresh
                self.source = "On-device AI"
            } else {
                self.more()
                self.source = "Built-in fallback"
            }
            self.busy = false
        }
    }
    func cancel() {
        task?.cancel()
        task = nil
        busy = false
    }
    func reset() {
        cancel()
        lines = []
        message = ""
        source = ""
        round = 0
        allowsAI = false
    }
}
