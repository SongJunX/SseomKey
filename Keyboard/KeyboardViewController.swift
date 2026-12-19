import UIKit
import SwiftUI

final class KeyboardViewController: UIInputViewController {
    private let board = KeyboardState()
    private var height: NSLayoutConstraint?
    private var host: UIHostingController<KeyboardView>?

    override func viewDidLoad() {
        super.viewDidLoad()
        board.controller = self
        let wrapper = UIHostingController(rootView: KeyboardView(board:board))
        wrapper.view.backgroundColor = .clear
        addChild(wrapper)
        wrapper.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(wrapper.view)
        NSLayoutConstraint.activate([
            wrapper.view.leftAnchor.constraint(equalTo:view.leftAnchor),
            wrapper.view.rightAnchor.constraint(equalTo:view.rightAnchor),
            wrapper.view.topAnchor.constraint(equalTo:view.topAnchor),
            wrapper.view.bottomAnchor.constraint(equalTo:view.bottomAnchor)
        ])
        wrapper.didMove(toParent:self)
        host = wrapper
    }
    override func viewWillAppear(_ animated:Bool) {
        super.viewWillAppear(animated)
        if height == nil {
            let constraint = view.heightAnchor.constraint(equalToConstant:290)
            constraint.priority = UILayoutPriority(999)
            constraint.isActive = true
            height = constraint
        }
        updateAppearance()
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let value:CGFloat = view.bounds.width > 600 ? 212 : 293
        if height?.constant != value { height?.constant = value }
    }
    private func updateAppearance() {
        switch textDocumentProxy.keyboardAppearance {
        case .dark?: host?.overrideUserInterfaceStyle = .dark
        case .light?: host?.overrideUserInterfaceStyle = .light
        default: host?.overrideUserInterfaceStyle = .unspecified
        }
    }
    override func textDidChange(_ textInput:UITextInput?) {
        super.textDidChange(textInput)
        updateAppearance()
        board.contextChanged()
    }
    override func selectionDidChange(_ textInput:UITextInput?) {
        super.selectionDidChange(textInput)
        board.contextChanged()
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        board.clear()
    }
}

@MainActor final class KeyboardState:ObservableObject {
    weak var controller: KeyboardViewController?
    enum Mode { case typing, draft, replies }
    @Published var mode:Mode = .typing
    @Published var korean = false
    @Published var symbols = false
    @Published var shifted = false
    @Published var message = ""
    @Published var choice = Choice()
    @Published var hint = ""
    let suggestions = Suggestions()
    private var engine = Hangul()
    private var lastContext:String?
    private var lastDocument:UUID?
    private var writing = false
    private var proxy:UITextDocumentProxy? { controller?.textDocumentProxy }

    func contextChanged() {
        guard !writing, mode == .typing, let proxy else { return }
        if lastDocument != proxy.documentIdentifier {
            engine.commit()
            lastDocument = proxy.documentIdentifier
        }
        if lastContext != proxy.documentContextBeforeInput.map({String($0.suffix(12))}) || proxy.selectedText?.isEmpty == false {
            engine.commit()
        }
    }
    func clear() {
        engine.commit()
        suggestions.reset()
        mode = .typing
        message = ""
        hint = ""
        shifted = false
        symbols = false
        lastContext = nil
        lastDocument = nil
    }
    func show(_ page:Mode) {
        engine.commit()
        hint = ""
        shifted = false
        symbols = false
        mode = page
        if page == .draft { suggestions.reset() }
        if page == .replies { recommend() }
    }
    func recommend() {
        if message.clean.isEmpty { suggestions.reset() }
        else { suggestions.start(message,choice) }
    }
    func paste() {
        guard controller?.hasFullAccess == true else {
            hint = "Paste needs Full Access. You can still enter a message here."
            return
        }
        guard let text = UIPasteboard.general.string?.message, !text.isEmpty else {
            hint = "Copy a message first, then tap Paste."
            return
        }
        message = text
        show(.replies)
    }
    func insert(_ text:String) {
        guard !text.isEmpty else { return }
        proxy?.insertText(text)
        clear()
    }
    func toggleLanguage() {
        engine.commit()
        shifted = false
        symbols = false
        korean.toggle()
    }
    func toggleSymbols() {
        engine.commit()
        shifted = false
        symbols.toggle()
    }
    func press(_ char: Character?) {
        let draft = mode == .draft
        if !draft { contextChanged() }
        let previous = draft ? message.last : proxy?.documentContextBeforeInput?.last
        let edit:Hangul.Edit
        if let char {
            edit = engine.input(char,after:previous)
            if !symbols { shifted = false }
        } else { edit = engine.backspace(after:previous) }
        if draft {
            if edit.erase && !message.isEmpty { message.removeLast() }
            message = String((message + edit.insert).suffix(600))
        } else if let proxy {
            writing = true
            if edit.erase { proxy.deleteBackward() }
            if !edit.insert.isEmpty { proxy.insertText(edit.insert) }
            lastContext = proxy.documentContextBeforeInput.map { String($0.suffix(12)) }
            lastDocument = proxy.documentIdentifier
            writing = false
        }
    }
}
