import SwiftUI

@main struct SseomApp: App {
    var body: some Scene {
        WindowGroup {
            RootView().tint(.accent).environment(\.locale, Locale(identifier:"en_US"))
        }
    }
}

struct Saved: Codable,Equatable,Identifiable {
    var id = UUID()
    let text:String
    let choice:Choice
}

@MainActor final class Library: ObservableObject {
    @Published var saved:[Saved] = [] {
        didSet { UserDefaults.standard.set(try? JSONEncoder().encode(saved),forKey:"savedReplies") }
    }
    @Published var notice:String?
    private var hideTask:Task<Void,Never>?
    init() {
        if let data = UserDefaults.standard.data(forKey:"savedReplies"),
           let items = try? JSONDecoder().decode([Saved].self,from:data) { saved = items }
    }
    func toggle(_ text:String,choice:Choice) {
        if let i = saved.firstIndex(where: { $0.text == text }) {
            saved.remove(at:i)
            notify("Removed from saved")
        } else {
            saved.insert(Saved(text:text,choice:choice),at:0)
            notify("Saved for later")
        }
    }
    func copy(_ text:String) {
        UIPasteboard.general.setItems([["public.utf8-plain-text":text]],options:[.localOnly:true,.expirationDate:Date().addingTimeInterval(600)])
        notify("Reply copied")
    }
    func notify(_ value:String) {
        hideTask?.cancel()
        notice = value
        UIAccessibility.post(notification:.announcement,argument:value)
        hideTask = Task { [weak self] in
            try? await Task.sleep(for:.seconds(1.65))
            if !Task.isCancelled { self?.notice = nil }
        }
    }
}
enum Screen:String,CaseIterable {
    case home="Reply", saved="Saved",keys="Keyboard"
    var icon:String {
        switch self { case .home:"bubble.left.and.bubble.right";case .saved:"bookmark";case .keys:"keyboard" }
    }
}

struct RootView: View {
    @StateObject private var library = Library()
    @StateObject private var replies = Suggestions()
    @State private var screen = Screen.home
    @State private var message = ""
    @State private var note = ""
    @State private var choice = Choice()
    @State private var settings = false
    @State private var showing = false
    @Environment(\.scenePhase) private var phase

    var body: some View {
        ZStack {
            Sky()
            VStack(spacing:0) {
                if !showing {
                    HStack(spacing:7) {
                        Image(systemName:"heart.fill").foregroundStyle(Color.action).font(.system(size:21))
                            .rotationEffect(.degrees(-10)).accessibilityHidden(true)
                        Text("SseomKey").headerFont(22)
                        Spacer()
                        RoundIcon(name:"gearshape",title:"Settings") { settings = true }
                    }.padding(.horizontal,23).padding(.top,6).padding(.bottom,4)
                }
                switch screen {
                case .home:
                    if showing {
                        Results(message:message,choice:choice,replies:replies) {
                            replies.reset()
                            showing = false
                        }
                    } else {
                        Composer(message:$message,note:$note,choice:$choice) {
                            replies.start(message,choice,note:note)
                            showing = true
                        }
                    }
                case .saved: Favorites { screen = .home }
                case .keys: Installation()
                }
            }
            .safeAreaInset(edge:.bottom,spacing:0) {
                if !showing {
                    HStack(spacing:0) {
                        ForEach(Screen.allCases,id:\.self) { item in
                            let active = item == screen
                            Button { screen = item } label: {
                                VStack(spacing:4) {
                                    Image(systemName:item.icon).symbolVariant(active ? .fill : .none)
                                        .font(.system(size:21,weight:.semibold)).frame(height:25)
                                    Text(item.rawValue).font(.system(size:12,weight:active ? .bold:.medium))
                                }.foregroundStyle(active ? Color.accent:Color.quiet)
                                    .frame(maxWidth:.infinity).frame(height:60).contentShape(Rectangle())
                            }.accessibilityAddTraits(active ? .isSelected:[])
                        }
                    }.padding(.horizontal,15).padding(.vertical,5).background(Color.card)
                        .overlay(alignment:.top) { Divider().opacity(0.42) }
                }
            }
            if let notice = library.notice {
                VStack {
                    Spacer()
                    Text(notice).font(.subheadline.bold()).foregroundStyle(Color.card)
                        .padding(.horizontal,20).padding(.vertical,12).background(Color.ink,in:Capsule())
                        .padding(.bottom,86)
                }.allowsHitTesting(false)
            }
            if phase != .active {
                ZStack { Sky();HeartArt() }.ignoresSafeArea()
            }
        }.foregroundStyle(Color.ink).buttonStyle(.plain)
            .environmentObject(library)
            .sensoryFeedback(.success,trigger:library.notice,condition:{_,new in new != nil})
            .sheet(isPresented:$settings) { SettingsView().environmentObject(library) }
            .onChange(of:phase) { _,state in
                if state == .background { replies.cancel() }
            }
    }
}

struct Composer: View {
    @Binding var message:String
    @Binding var note:String
    @Binding var choice:Choice
    var perform:()->Void
    @State private var example = 0
    @FocusState private var editing:Bool
    @FocusState private var writingNote:Bool
    @EnvironmentObject private var library:Library
    var body:some View {
        GeometryReader { area in
            let small = area.size.width < 370 || area.size.height < 640
            ScrollView {
                VStack(spacing:0) {
                    HStack(spacing:0) {
                        VStack(alignment:.leading,spacing:2) {
                            Text("What do")
                            HStack(spacing:0) { Text("I "); Text("say?").foregroundStyle(Color.accent) }
                        }.font(.system(size:small ? 31 : 37,weight:.heavy,design:.rounded))
                            .tracking(-1.7).lineLimit(1).minimumScaleFactor(0.78)
                        Spacer()
                        HeartArt(size:small ? 83:min(119,area.size.width*0.31)).padding(.trailing,6)
                    }.padding(.leading,3).frame(height:small ? 86:min(128,area.size.height*0.165))
                        .padding(.bottom,small ? 6:9)
                    VStack(alignment:.leading,spacing:9) {
                        HStack {
                            Text("Their text").headerFont(17).lineLimit(1).minimumScaleFactor(0.74)
                            Spacer()
                            if !message.isEmpty {
                                Button { message = ""; note = ""; editing = true } label: {
                                    Image(systemName:"xmark.circle.fill").font(.title3).foregroundStyle(Color.hint)
                                        .frame(width:30,height:34)
                                }.accessibilityLabel("Clear message")
                            }
                            ChatImport { chat in
                                message = chat
                                note = ""
                                editing = false
                                writingNote = false
                            }
                            Button {
                                if let text = UIPasteboard.general.string?.message, !text.isEmpty {
                                    message = text
                                    note = ""
                                    writingNote = false
                                    editing = false
                                } else { library.notify("Copy some text first") }
                            } label: {
                                Label("Paste",systemImage:"doc.on.clipboard").softButton()
                            }
                        }
                        TextField("",text:$message,prompt:Text("Paste one text or a chat ending with their message").foregroundStyle(Color.hint),axis:.vertical)
                            .lineLimit(2...4).font(.system(size:16)).accessibilityIdentifier("conversation").focused($editing).accessibilityLabel("Their message")
                            .autocorrectionDisabled().textInputAutocapitalization(.never)
                            .onChange(of:message) { _,new in
                                if new.count > 600 { message = new.message;library.notify("Using the last 600 characters") }
                            }
                        HStack {
                            Button {
                                message = Replies.examples[example]
                                note = ""
                                writingNote = false
                                example = (example+1) % Replies.examples.count
                                editing = false
                            } label: {
                                Label("Try an example",systemImage:"shuffle").font(.system(size:14,weight:.medium)).foregroundStyle(Color.quiet)
                                    .frame(height:27)
                            }
                            Spacer()
                            Text("\(message.count) / 600").font(.system(size:13,design:.rounded)).foregroundStyle(Color.hint)
                        }
                        Divider()
                        HStack {
                            Image(systemName:"pencil.line").foregroundStyle(Color.accent)
                            TextField("What I want to say or do (optional)",text:$note,axis:.vertical)
                                .lineLimit(1...3).font(.subheadline).focused($writingNote)
                                .accessibilityIdentifier("personalNote").autocorrectionDisabled()
                                .onChange(of:note) { _,new in
                                    if new.count > 140 { note = String(new.prefix(140)) }
                                }
                        }.frame(minHeight:27)
                    }.padding(.horizontal,18).padding(.vertical,13).surface()
                        .overlay { if editing || writingNote { RoundedRectangle(cornerRadius:23).stroke(Color.accent.opacity(0.5),lineWidth:1.5) } }
                    Spacer(minLength:small ? 13:18)
                    StylePicker(choice:$choice,compact:small)
                    Spacer(minLength:small ? 15:21)
                    ActionButton(title:"Get AI replies") {
                        guard !message.clean.isEmpty else {
                            editing = true
                            library.notify("Enter a message or try an example")
                            return
                        }
                        editing = false
                        writingNote = false
                        perform()
                    }.accessibilityIdentifier("suggest")
                }.padding(.horizontal,21).padding(.bottom,small ? 17:23).frame(minHeight:area.size.height)
                    .contentShape(Rectangle()).onTapGesture { editing = false; writingNote = false }
            }.scrollDismissesKeyboard(.interactively)
        }
    }
}
