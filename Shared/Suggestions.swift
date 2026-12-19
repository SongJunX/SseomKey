import SwiftUI

@MainActor final class Suggestions: ObservableObject {
    @Published private(set) var drafts: [Draft] = []
    @Published private(set) var busy = false
    @Published private(set) var issue: String?
    private var task: Task<Void,Never>?
    private var message = ""
    private var note = ""
    private var choice = Choice()
    private var previous = [String]()
    typealias Writer = (String, Choice, String, [String]) async throws -> [Draft]
    private let writer: Writer

    init(writer: @escaping Writer = OnDevice.generate) {
        self.writer = writer
    }

    func start(_ text: String, _ style: Choice, note: String = "") {
        reset()
        message = text.message
        self.note = String(note.clean.prefix(140))
        choice = style
        generate()
    }

    func generate() {
        guard !busy, !message.isEmpty else { return }
        issue = nil
        busy = true
        drafts = []
        task = Task { [weak self, writer, message, choice, note, previous] in
            do {
                let fresh = try await writer(message, choice, note, previous)
                guard !Task.isCancelled, let self else { return }
                self.drafts = fresh
                self.previous = fresh.map(\.text)
            } catch {
                guard !Task.isCancelled else { return }
                self?.issue = error.localizedDescription
            }
            self?.busy = false
            self?.task = nil
        }
    }

    func cancel() {
        task?.cancel()
        task = nil
        busy = false
    }

    func reset() {
        cancel()
        message = ""
        note = ""
        previous = []
        drafts = []
        issue = nil
    }

    deinit { task?.cancel() }
}
