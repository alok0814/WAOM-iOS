import SwiftUI
import AVFoundation // AVFoundationをインポート

@main
struct WAOMApp: App {
    @StateObject private var manager = ConnectivityManager()
    
    // ▼ ここを追加 ▼
    init() {
        // アプリのオーディオセッションを設定
        do {
            // サイレントモードでも音を鳴らす設定 (.playback)
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            print("オーディオセッションの設定が完了しました。")
        } catch {
            print("オーディオセッションの設定に失敗しました: \(error.localizedDescription)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(manager)
        }
    }
}
