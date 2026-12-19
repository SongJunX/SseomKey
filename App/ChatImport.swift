import SwiftUI
import PhotosUI

struct ChatImport: View {
    let use: (String) -> Void
    @EnvironmentObject private var library: Library
    @State private var photo: PhotosPickerItem?
    @State private var scanning = false
    @State private var lines = [ChatLine]()
    @State private var reviewing = false

    var body: some View {
        PhotosPicker(selection:$photo,matching:.images) {
            Group {
                if scanning { ProgressView().controlSize(.small) }
                else { Image(systemName:"photo.on.rectangle").font(.system(size:18,weight:.medium)) }
            }.foregroundStyle(Color.accent).frame(width:38,height:36)
                .background(Color.tintSoft,in:Capsule())
        }.accessibilityLabel("Read a chat screenshot").accessibilityIdentifier("scanChat")
            .disabled(scanning)
            .task(id:photo) {
                guard let photo else { return }
                scanning = true
                defer { scanning = false; self.photo = nil }
                do {
                    guard let data = try await photo.loadTransferable(type:Data.self) else { throw CocoaError(.fileReadUnknown) }
                    let found = try await Task.detached(priority:.userInitiated) { try ChatReader.read(data) }.value
                    try Task.checkCancellation()
                    guard !found.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
                    lines = found
                    reviewing = true
                } catch {
                    if !Task.isCancelled { library.notify("Couldn’t read the screenshot. Try pasting the chat.") }
                }
            }
            .sheet(isPresented:$reviewing,onDismiss:{ lines.removeAll() }) {
                NavigationStack {
                    List {
                        Text("Choose who sent each line you want to include. Leave the rest unselected. End with their message. You can edit the text next.")
                            .font(.subheadline).foregroundStyle(.secondary)
                        ForEach($lines) { $line in
                            VStack(alignment:.leading,spacing:9) {
                                Text(line.text)
                                HStack(spacing:10) {
                                    speaker("Them",.them,$line)
                                    speaker("Me",.me,$line)
                                }
                            }.padding(.vertical,4)
                        }
                    }.navigationTitle("Import chat").navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement:.cancellationAction) { Button("Cancel") { reviewing = false } }
                            ToolbarItem(placement:.confirmationAction) {
                                Button("Import") {
                                    use(ChatReader.transcript(lines))
                                    reviewing = false
                                }.disabled(lines.last(where: { $0.speaker != .skip })?.speaker != .them)
                            }
                        }
                }
            }
    }

    private func speaker(_ label: String, _ role: ChatLine.Speaker, _ line: Binding<ChatLine>) -> some View {
        let selected = line.wrappedValue.speaker == role
        return Button {
            line.wrappedValue.speaker = selected ? .skip : role
        } label: {
            Label(label,systemImage:selected ? "checkmark.circle.fill":"circle")
                .font(.subheadline.weight(.semibold)).padding(.horizontal,12).padding(.vertical,7)
                .foregroundStyle(selected ? Color.white:Color.accent)
                .background(selected ? Color.accent:Color.tintSoft,in:Capsule())
        }.buttonStyle(.borderless)
    }
}
