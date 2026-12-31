import SwiftUI
import AVFoundation
struct Failure: LocalizedError {
 let why:String
 var errorDescription:String? {why}
 init(_ s:String){why=s}
}
func run(_ exe:String,_ args:[String]) throws {
 let p=Process()
 p.executableURL=URL(fileURLWithPath:exe)
 p.arguments=args
 p.standardError=FileHandle.nullDevice
 try p.run()
 p.waitUntilExit()
 if p.terminationStatus != 0 {throw Failure("转换失败，请检查文件完整性与写入权限")}
}
func convert(_ u:URL) throws -> URL {
 let fm=FileManager.default
 let f=try FileHandle(forReadingFrom:u)
 defer {try? f.close()}
 if try f.read(upToCount:8)==Data("CTENFDAM".utf8){throw Failure("加密 NCM，请使用未加密版本")}
 let dir=u.deletingLastPathComponent()
 let tmp=dir.appendingPathComponent(".yz-"+UUID().uuidString)
 try fm.createDirectory(at:tmp,withIntermediateDirectories:false)
 defer {try? fm.removeItem(at:tmp)}
 let wav=tmp.appendingPathComponent("input.wav"), mp=tmp.appendingPathComponent("out.mp3")
 guard let audio=try? AVAudioFile(forReading:u), audio.length>0 else {throw Failure("无法读取，可能未下载完、已加密或格式不支持")}
 let copy=audio.fileFormat.streamDescription.pointee.mFormatID == kAudioFormatMPEGLayer3
 if !copy {
 try run("/usr/bin/afconvert",[u.path,wav.path,"-f","WAVE","-d","LEI16@44100","-c","2"])
 try run(Bundle.main.bundleURL.appendingPathComponent("Contents/MacOS/lame").path,["--silent","-b","256",wav.path,mp.path])
 let check=try AVAudioFile(forReading:mp)
 guard check.length>0 else {throw Failure("输出为空")}
 }
 let name=u.lastPathComponent.lowercased().hasSuffix(".mp3.tmp") ? String(u.lastPathComponent.dropLast(8)) : u.deletingPathExtension().lastPathComponent
 var i=0
 while true {
 let dest=dir.appendingPathComponent(name+(i==0 ? "" : " (\(i))")+".mp3")
 if !fm.fileExists(atPath:dest.path){
 try fm.copyItem(at:copy ? u : mp,to:dest)
 return dest
 }
 i+=1
 }
}
class Queue:ObservableObject {
 @Published var rows=[String]()
 @Published var total=0; @Published var done=0; @Published var good=0
 @Published var last:URL?
 let worker=DispatchQueue(label:"audio")
 func add(_ files:[URL]){
 guard !files.isEmpty else{return}
 if total==done {rows=[];total=0;done=0;good=0;last=nil}
 total+=files.count
 for u in files {
 worker.async {
 let result=Result{try convert(u)}
 DispatchQueue.main.async {
 self.done+=1
 switch result {
 case .success(let v): self.good+=1;self.last=v;self.rows.insert("✓   "+v.lastPathComponent,at:0)
 case .failure(let e): self.rows.insert("×   "+u.lastPathComponent+"  ·  "+e.localizedDescription,at:0)
 }
 }
 }
 }
 }
}
struct Home:View {
 @StateObject var q=Queue()
 @State var hover=false
 var body:some View {
 VStack(spacing:16){
 HStack{Text("音转").font(.largeTitle.bold());Text("MP3").foregroundColor(.teal).bold();Spacer();Label("本机处理",systemImage:"lock.fill").foregroundColor(.secondary)}
 VStack(spacing:10){
 Image(systemName:"waveform").font(.system(size:38)).foregroundColor(.teal)
 Text("拖入音频文件").font(.title2.bold())
 Text("支持多选 · 加密 NCM 将跳过").foregroundColor(.secondary)
 Button("选择文件…"){
 let p=NSOpenPanel();p.allowsMultipleSelection=true
 if p.runModal() == .OK {q.add(p.urls)}
 }.buttonStyle(.borderedProminent).tint(.teal).controlSize(.large)
 }.frame(maxWidth:.infinity).padding(.vertical,20).background(Color.teal.opacity(hover ? 0.22 : 0.08)).cornerRadius(16)
 .onDrop(of:["public.file-url"],isTargeted:$hover){items in
 for item in items {item.loadDataRepresentation(forTypeIdentifier:"public.file-url"){d,_ in
 if let d=d,let u=URL(dataRepresentation:d,relativeTo:nil),u.isFileURL {DispatchQueue.main.async{q.add([u])}}
 }}
 return true}
 HStack{Text(q.total==0 ? "保留原件 · 同目录保存 · 重名自动编号" : "已处理 \(q.done)/\(q.total)    成功 \(q.good)    跳过 \(q.done-q.good)");Spacer()
 if let u=q.last {Button("在访达中显示"){NSWorkspace.shared.activateFileViewerSelecting([u])}}}
 if q.total>q.done {ProgressView(value:Double(q.done),total:Double(q.total))}
 ScrollView{LazyVStack(alignment:.leading,spacing:9){ForEach(q.rows.indices,id:\.self){i in Text(q.rows[i]).textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading)}}}
 }.padding(24).frame(minWidth:540,minHeight:470)
 }
}
@main struct Yin:App {
 init(){
 if CommandLine.arguments.contains("--test"){
 for s in CommandLine.arguments.dropFirst(2){do{print(try convert(URL(fileURLWithPath:s)))}catch{print(error.localizedDescription)}}
 exit(0)
 }
 }
 var body:some Scene{WindowGroup("音转"){Home()}}
}
