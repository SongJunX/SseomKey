import SwiftUI
import UIKit

private extension Color {
    static let rose = Color(red:0.94,green:0.19,blue:0.39)
    static let blush = Color(red:1,green:0.92,blue:0.94)
}

struct KeyboardView: View {
    @ObservedObject var board:KeyboardState
    @Environment(\.colorScheme) var scheme
    private var keyColor:Color { scheme == .dark ? Color(white:0.32) : .white }
    private var modifierColor:Color { scheme == .dark ? Color(white:0.19) : Color(red:0.73,green:0.75,blue:0.79) }
    private var rows:[[Character]] {
        var list:[String]
        if board.symbols {
            list = board.shifted ? ["[]{}#%^*+=", "_\\|~<>€£¥•", ".,?!'♡…"] : ["1234567890","-/:;()₩&@\"",".,?!'~♥"]
        } else if board.korean {
            list = [board.shifted ? "ㅃㅉㄸㄲㅆㅛㅕㅑㅒㅖ":"ㅂㅈㄷㄱㅅㅛㅕㅑㅐㅔ","ㅁㄴㅇㄹㅎㅗㅓㅏㅣ","ㅋㅌㅊㅍㅠㅜㅡ"]
        } else {
            list = ["qwertyuiop","asdfghjkl","zxcvbnm"].map { board.shifted ? $0.uppercased():$0 }
        }
        return list.map(Array.init)
    }
    var body:some View {
        GeometryReader { geo in
            let small = geo.size.height < 255
            let gap:CGFloat = small ? 4:7
            let rowHeight = max(26,(geo.size.height-(small ? 39:53)-gap*3-8)/4)
            VStack(spacing:gap) {
                if board.mode == .replies {
                    ReplyBoard(board:board,replies:board.suggestions,small:small)
                } else {
                    toolbar.frame(height:small ? 31:42)
                    ForEach(0..<3,id:\.self) { index in
                        HStack(spacing:5) {
                            if index == 2 {
                                Button { board.shifted.toggle() } label:{
                                    if board.symbols { Text(board.shifted ? "123":"#+=").font(.system(size:14)) }
                                    else { Image(systemName:board.shifted ? "shift.fill":"shift") }
                                }.buttonStyle(KeyStyle(color:board.shifted ? keyColor:modifierColor))
                                    .frame(width:geo.size.width*0.115).accessibilityLabel("Shift")
                                Spacer(minLength:0).frame(width:geo.size.width*0.013)
                            }
                            ForEach(rows[index],id:\.self) { key in
                                Button { board.press(key) } label:{
                                    Text(String(key)).font(.system(size:small ? 19:22))
                                }.buttonStyle(KeyStyle(color:keyColor))
                            }
                            if index == 2 {
                                Spacer(minLength:0).frame(width:geo.size.width*0.013)
                                RepeatDelete(color:UIColor(modifierColor)) { board.press(nil) }.frame(width:geo.size.width*0.115)
                            }
                        }.padding(.horizontal,index == 1 && rows[index].count == 9 ? geo.size.width*0.05 : 0)
                            .frame(height:rowHeight)
                    }
                    HStack(spacing:5) {
                        Button(board.symbols ? (board.korean ? "한글":"ABC"):"123") { board.toggleSymbols() }
                            .buttonStyle(KeyStyle(color:modifierColor)).frame(width:geo.size.width*0.128)
                        Globe(controller:board.controller).frame(width:geo.size.width*0.11)
                            .background(modifierColor,in:RoundedRectangle(cornerRadius:7))
                        Button(board.korean ? "ABC":"한글") { board.toggleLanguage() }
                            .buttonStyle(KeyStyle(color:modifierColor)).frame(width:geo.size.width*0.127)
                        Button(board.korean ? "space":"space") { board.press(" ") }.buttonStyle(KeyStyle(color:keyColor))
                        Button(".") { board.press(".") }.buttonStyle(KeyStyle(color:keyColor)).frame(width:geo.size.width*0.082)
                        Button {
                            if board.mode == .draft { board.show(.replies) } else { board.press("\n") }
                        } label: {
                            if board.mode == .draft { Text("Go").foregroundStyle(.white).bold() }
                            else { Image(systemName:"return") }
                        }.buttonStyle(KeyStyle(color:board.mode == .draft ? .rose:modifierColor))
                            .frame(width:geo.size.width*0.164).accessibilityLabel(board.mode == .draft ? "Go":"Return")
                    }.font(.system(size:15)).frame(height:rowHeight)
                }
            }.padding(.horizontal,5).padding(.vertical,4)
        }.background(scheme == .dark ? Color(white:0.12):Color(red:0.855,green:0.868,blue:0.902))
            .buttonStyle(.plain).ignoresSafeArea()
    }

    @ViewBuilder private var toolbar:some View {
        HStack(spacing:5) {
            if board.mode == .draft {
                Button { board.show(.replies) } label:{ Image(systemName:"chevron.backward").frame(width:30,height:35) }.accessibilityLabel("Back")
                HStack {
                    Text(board.message.isEmpty ? "Type their message":board.message)
                        .foregroundStyle(board.message.isEmpty ? .secondary:.primary).lineLimit(1).truncationMode(.head)
                    Spacer(minLength:0)
                    if !board.message.isEmpty {
                        Button { board.message = "" } label:{ Image(systemName:"xmark.circle.fill").foregroundStyle(.secondary) }.accessibilityLabel("Delete")
                    }
                }.padding(.horizontal,9).frame(maxWidth:.infinity,maxHeight:.infinity).background(keyColor,in:RoundedRectangle(cornerRadius:10))
                Button("Go") { board.show(.replies) }.fontWeight(.bold).foregroundStyle(Color.rose).padding(.trailing,5)
            } else {
                Button { board.show(.replies) } label: {
                    Label("Reply",systemImage:"heart.fill").font(.system(size:15,weight:.bold)).foregroundStyle(.white)
                        .padding(.horizontal,15).frame(maxHeight:.infinity).background(Color.rose,in:Capsule())
                }
                Button { board.paste();if board.mode == .typing { board.mode = .replies } } label: {
                    Label("Paste",systemImage:"doc.on.clipboard").font(.system(size:14,weight:.medium))
                        .padding(.horizontal,7).frame(maxHeight:.infinity).contentShape(Rectangle())
                }
                Spacer(minLength:0)
                ForEach(["♡","?","!"],id:\.self) { mark in
                    Button(mark) { board.press(mark.first) }.font(.system(size:19,weight:.medium)).frame(width:32,height:34)
                }
            }
        }.font(.system(size:15)).padding(.horizontal,4).padding(.vertical,2)
    }
}
private struct KeyStyle:ButtonStyle {
    let color:Color
    func makeBody(configuration:Configuration) -> some View {
        configuration.label.lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth:.infinity,maxHeight:.infinity)
            .background(configuration.isPressed ? Color.gray.opacity(0.45) : color,in:RoundedRectangle(cornerRadius:7))
            .contentShape(Rectangle()).shadow(color:.black.opacity(0.24),radius:0,y:1)
    }
}

private struct ReplyBoard:View {
    @ObservedObject var board: KeyboardState
    @ObservedObject var replies: Suggestions
    let small:Bool
    var body:some View {
        VStack(spacing:small ? 3:6) {
            HStack(spacing:6) {
                Globe(controller:board.controller).frame(width:32)
                Button { board.clear() } label:{Image(systemName:"keyboard").font(.system(size:20)).frame(width:35,height:34)}.accessibilityLabel("Back to keyboard")
                Button { board.show(.draft) } label:{
                    HStack(spacing:6) {
                        Image(systemName:"pencil")
                        Text(board.message.isEmpty ? "Type here":board.message).lineLimit(1).truncationMode(.head)
                        Spacer(minLength:1)
                    }.padding(.horizontal,9).frame(maxWidth:.infinity,maxHeight:.infinity).background(Color(uiColor:.secondarySystemGroupedBackground),in:RoundedRectangle(cornerRadius:11))
                }.accessibilityLabel("Type their message")
                Button { board.paste() } label:{
                    Text("Paste").foregroundStyle(.white).bold().padding(.horizontal,11).frame(maxHeight:.infinity).background(Color.rose,in:RoundedRectangle(cornerRadius:11))
                }
            }.frame(height:small ? 31:38)
            HStack(spacing:4) {
                Menu {
                    ForEach(Stage.allCases) { stage in
                        Button(stage.rawValue) {
                            board.choice.stage = stage
                            board.choice.polite = stage == .first
                            board.recommend()
                        }
                    }
                } label:{
                    HStack(spacing:3) { Text(board.choice.stage.rawValue); Image(systemName:"chevron.down").font(.caption2) }
                }
                Button(board.choice.speech) { board.choice.polite.toggle();board.recommend() }
                Spacer(minLength:0)
                if replies.busy { ProgressView().controlSize(.mini) }
                if replies.allowsAI {
                    Button(replies.busy ? "Stop":"Try AI") { if replies.busy { replies.cancel() } else { replies.generate() } }
                        .foregroundStyle(Color.rose)
                }
                if !replies.lines.isEmpty {
                    Button { replies.more() } label: { Image(systemName:"arrow.clockwise").frame(width:28,height:29) }.accessibilityLabel("Refresh replies")
                }
            }.fontWeight(.medium).buttonStyle(.bordered).controlSize(.small).frame(height:small ? 26:32)
            HStack(spacing:4) {
                ForEach(Tone.allCases) { tone in
                    let active = board.choice.tone == tone
                    Button {
                        board.choice.tone = tone
                        board.recommend()
                    } label:{
                        Text(tone.rawValue).fontWeight(active ? .bold:.medium).foregroundStyle(active ? Color.white:Color.primary)
                            .frame(maxWidth:.infinity,maxHeight:.infinity).background(active ? Color.rose:Color(uiColor:.secondarySystemGroupedBackground),in:Capsule())
                    }.accessibilityAddTraits(active ? .isSelected:[])
                }
            }.frame(height:small ? 26:33)
            if replies.lines.isEmpty {
                VStack(spacing:small ? 4:10) {
                    Text("What did they say?").font(.headline)
                    Text(board.hint.isEmpty ? "Enter a message to get three replies.":board.hint)
                        .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    Button("Try an example") { board.message = Replies.examples[0];board.show(.replies) }
                        .foregroundStyle(Color.rose).bold().padding(6)
                }.frame(maxWidth:.infinity,maxHeight:.infinity).padding(.horizontal,10)
                    .background(Color(uiColor:.secondarySystemGroupedBackground),in:RoundedRectangle(cornerRadius:14))
            } else {
                if !board.hint.isEmpty {
                    Button(board.hint) {board.hint = ""}.font(.caption2).lineLimit(1).minimumScaleFactor(0.65)
                }
                ForEach(replies.lines,id:\.self) { reply in
                    Button { board.insert(reply) } label:{
                        HStack(spacing:5) {
                            Text(reply).multilineTextAlignment(.leading).lineLimit(2).minimumScaleFactor(0.79)
                            Spacer(minLength:0)
                            Image(systemName:"arrow.up.left").foregroundStyle(Color.rose)
                        }.padding(.horizontal,12).frame(maxWidth:.infinity,maxHeight:.infinity)
                            .background(Color(uiColor:.secondarySystemGroupedBackground),in:RoundedRectangle(cornerRadius:11))
                    }.accessibilityHint("Insert into your conversation")
                }
            }
        }.font(.system(size:small ? 13:15)).frame(maxHeight:.infinity)
    }
}

private struct Globe:UIViewRepresentable {
    weak var controller:KeyboardViewController?
    func makeUIView(context:Context) -> UIButton {
        let b = UIButton(type:.system)
        b.setImage(UIImage(systemName:"globe"),for:.normal)
        b.tintColor = .label
        b.accessibilityLabel = "Next keyboard"
        b.addTarget(controller, action:#selector(UIInputViewController.handleInputModeList(from:with:)), for:.allTouchEvents)
        return b
    }
    func updateUIView(_ view:UIButton,context:Context){}
}

private struct RepeatDelete:UIViewRepresentable {
    let color:UIColor
    let perform:()->Void
    func makeUIView(context:Context) -> DeleteButton {
        let b = DeleteButton()
        b.setImage(UIImage(systemName:"delete.left"),for:.normal)
        b.tintColor = .label
        b.layer.cornerRadius = 7
        b.accessibilityLabel = "Delete"
        b.addTarget(b,action:#selector(DeleteButton.begin),for:.touchDown)
        b.addTarget(b,action:#selector(DeleteButton.finish),for:[.touchUpInside,.touchUpOutside,.touchCancel,.touchDragExit])
        return b
    }
    func updateUIView(_ button:DeleteButton,context:Context) {
        button.performEdit = perform
        button.backgroundColor = color
    }
    final class DeleteButton:UIButton {
        var performEdit:(()->Void)?
        var job:Task<Void,Never>?
        @objc func begin() {
            finish()
            performEdit?()
            job = Task { [weak self] in
                try? await Task.sleep(for:.milliseconds(420))
                while !Task.isCancelled, self?.window != nil {
                    self?.performEdit?()
                    try? await Task.sleep(for:.milliseconds(86))
                }
            }
        }
        @objc func finish() { job?.cancel();job = nil }
        override func didMoveToWindow() { super.didMoveToWindow();if window == nil {finish()} }
        override func accessibilityActivate() -> Bool { performEdit?();return true }
    }
}
