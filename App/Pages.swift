import SwiftUI

struct ReplyCell: View {
    var text:String
    var choice:Choice
    var index:Int?
    @EnvironmentObject private var library:Library
    var body: some View {
        let saved = library.saved.contains { $0.text == text }
        VStack(alignment:.leading,spacing:10) {
            HStack(spacing:6) {
                Image(choice.tone.asset).resizable().frame(width:22,height:22).accessibilityHidden(true)
                Text(index.map { "Reply \($0)" } ?? choice.tone.rawValue)
                    .font(.system(size:14,weight:.semibold)).foregroundStyle(Color.quiet)
                Spacer()
                Button { library.toggle(text,choice:choice) } label: {
                    Image(systemName:saved ? "bookmark.fill":"bookmark").font(.system(size:19,weight:.medium))
                        .foregroundStyle(saved ? Color.accent:Color.hint).frame(width:36,height:36)
                }.accessibilityLabel(saved ? "Unsave reply":"Save reply")
                Button { library.copy(text) } label: { Label("Copy",systemImage:"doc.on.doc").softButton() }
            }
            Text(text).font(.system(size:18,weight:.medium)).lineSpacing(4).fixedSize(horizontal:false,vertical:true)
                .textSelection(.enabled).padding(.bottom,4)
        }.padding(17).surface(21)
    }
}
struct Results: View {
    let message:String
    let choice:Choice
    @ObservedObject var replies:Suggestions
    var back:()->Void
    var body:some View {
        VStack(spacing:8) {
            HStack {
                RoundIcon(name:"chevron.left",title:"Back",perform:back)
                Spacer()
                Text("Your replies").headerFont(19)
                Spacer()
                Button(action:back) { Text("Edit").font(.system(size:16,weight:.bold)).foregroundStyle(Color.accent).frame(width:42,height:42) }
            }.padding(.horizontal,20).padding(.top,8)
            ScrollView {
                VStack(alignment:.leading,spacing:13) {
                    Text(message).font(.system(size:16)).lineLimit(4).truncationMode(.head)
                        .padding(16).background(Color.card.opacity(0.84),in:RoundedRectangle(cornerRadius:18))
                    Text([choice.stage.rawValue,choice.tone.rawValue,choice.speech].joined(separator:"  ·  "))
                        .font(.subheadline.weight(.medium)).foregroundStyle(Color.accent)
                        .padding(.bottom,8).padding(.leading,3)
                    HStack(spacing:5) {
                        Text("Pick a reply").headerFont(23)
                        Spacer()
                        if replies.busy { ProgressView().controlSize(.small) }
                        Text(replies.busy ? "Writing…":replies.source).font(.caption).foregroundStyle(Color.quiet)
                    }.padding(.bottom,2)
                    ForEach(replies.lines.indices,id:\.self) { i in
                        ReplyCell(text:replies.lines[i],choice:choice,index:i+1)
                    }
                    Text("Give it a read before you hit send.").font(.footnote).foregroundStyle(Color.quiet)
                        .frame(maxWidth:.infinity).padding(.vertical,6)
                }.padding(20)
            }
            HStack(spacing:10) {
                if replies.allowsAI {
                    Button {
                        replies.more()
                    } label:{ Label("More ideas",systemImage:"arrow.clockwise").headerFont(16).frame(maxWidth:.infinity).frame(height:58).surface(18) }
                    ActionButton(title:replies.busy ? "Cancel":"Try AI") {
                        if replies.busy { replies.cancel() } else { replies.generate() }
                    }
                } else {
                    ActionButton(title:"More replies",icon:"arrow.clockwise") { replies.more() }
                }
            }.padding(.horizontal,20).padding(.bottom,12)
        }
    }
}
struct Favorites: View {
    var compose:()->Void
    @EnvironmentObject private var library:Library
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:15) {
                Text("Saved").headerFont(32).padding(.top,20)
                Text("\(library.saved.count) saved").foregroundStyle(Color.quiet)
                if library.saved.isEmpty {
                    VStack(spacing:13) {
                        HeartArt(size:129)
                        Text("Keep a good line handy").headerFont(21)
                        Text("Tap the bookmark on any reply.").foregroundStyle(Color.quiet)
                        Button(action:compose) { Text("Write a reply").softButton() }.padding(.top,5)
                    }.frame(maxWidth:.infinity).padding(.vertical,75)
                } else {
                    LazyVStack(spacing:13) {
                        ForEach(library.saved) { row in ReplyCell(text:row.text,choice:row.choice) }
                    }
                }
            }.frame(maxWidth:.infinity,alignment:.leading).padding(.horizontal,21).padding(.bottom,24)
        }
    }
}
struct Installation: View {
    @State private var sample = ""
    @FocusState private var focus:Bool
    private let steps = [
        ("Open iPhone Settings","Go to General → Keyboard → Keyboards."),
        ("Add SseomKey","Tap Add New Keyboard and choose SseomKey."),
        ("Use it in a chat","Hold the globe, choose SseomKey, then tap Reply above the keys.")
    ]
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:18) {
                HStack {
                    Text("Set up your keyboard").headerFont(27)
                    Spacer()
                    HeartArt(size:83)
                }
                VStack(alignment:.leading,spacing:21) {
                    ForEach(steps.indices,id:\.self) { i in
                        HStack(alignment:.top,spacing:12) {
                            Text("\(i+1)").font(.headline).foregroundStyle(Color.accent)
                                .frame(width:32,height:32).background(Color.tintSoft,in:Circle())
                            VStack(alignment:.leading,spacing:6) {
                                Text(steps[i].0).headerFont(17)
                                Text(steps[i].1).font(.subheadline).foregroundStyle(Color.quiet).lineSpacing(3).fixedSize(horizontal:false,vertical:true)
                            }
                        }
                    }
                }.frame(maxWidth:.infinity,alignment:.leading).padding(20).surface()
                ActionButton(title:"Open app settings",icon:"gearshape") {
                    if let url = URL(string:UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                }
                Text("Full Access is optional").headerFont(18).padding(.top,6)
                Text("Type and get replies without Full Access. To paste into the keyboard, enable Allow Full Access for SseomKey. Secure fields and some apps use the system keyboard.")
                    .font(.subheadline).foregroundStyle(Color.quiet).lineSpacing(4)
                TextField("Try your keyboard here",text:$sample,axis:.vertical)
                    .lineLimit(1...3).focused($focus).padding(18).surface(17).autocorrectionDisabled()
                    .accessibilityIdentifier("testField")
                if focus { Button { focus = false; sample = "" } label:{ Text("Finish testing").softButton() } }
            }.padding(.horizontal,21).padding(.bottom,16)
        }.scrollDismissesKeyboard(.interactively)
    }
}
struct SettingsView:View {
    @EnvironmentObject private var library:Library
    @Environment(\.dismiss) private var dismiss
    @State private var confirm = false
    var body:some View {
        NavigationStack {
            List {
                Section("Suggestions") {
                    Label(OnDevice.available ? "On-device AI available":"Built-in replies",systemImage:"sparkles")
                    Text("SseomKey offers built-in replies for familiar topics. On supported devices you can try on-device AI. We use it automatically for unfamiliar topics when available. Messages flagged as sensitive use built-in suggestions. Always review replies before sending.")
                }
                Section("Privacy policy") {
                    Label("No data collected",systemImage:"lock.shield")
                    Text("SseomKey processes your messages and keystrokes on this device. We never send them to a server or use them for ads, tracking, or training. Even with Full Access, we only request clipboard text when you tap Paste.")
                    Text("We do not keep a message history. Bookmarked replies and their style settings are stored in the app. Tap the bookmark again or clear all below to remove them. Device backups may include app data. Copied replies expire from this device’s clipboard after ten minutes.")
                    Text("Tapping a suggestion in the keyboard inserts it in the host app. That app controls sending and storage. Remove the keyboard in Settings → General → Keyboard → Keyboards.")
                    Button("Clear saved replies",role:.destructive) { confirm = true }.disabled(library.saved.isEmpty)
                }
                Section("About") { LabeledContent("SseomKey",value:Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0") }
            }.font(.subheadline).lineSpacing(4).navigationTitle("Settings").navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement:.confirmationAction){ Button("Done") { dismiss() } } }
                .confirmationDialog("Delete all saved replies?",isPresented:$confirm,titleVisibility:.visible) {
                    Button("Delete all",role:.destructive){ library.saved = [] }
                    Button("Cancel",role:.cancel){}
                }
        }
    }
}
