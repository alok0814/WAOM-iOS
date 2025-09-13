import Foundation
import AVFoundation

class AudioManager {
    // 再生中のプレイヤーを管理するための辞書
    private var audioPlayers: [String: AVAudioPlayer] = [:]
    
    // 指定された名前のサウンドを再生するメソッド
    func playSound(named fileName: String) {
        // すでに再生中なら何もしない
        guard audioPlayers[fileName] == nil else { return }

        // ファイル名から拡張子を除いた部分を取得（例: "C4.wav" -> "C4"）
        let soundName = fileName.split(separator: ".").first.map(String.init) ?? fileName
        
        // プロジェクト内からサウンドファイルを探す
        guard let soundURL = Bundle.main.url(forResource: soundName, withExtension: "wav") else {
            print("\(fileName) が見つかりません")
            return
        }
        
        do {
            // AVAudioPlayerを作成
            let player = try AVAudioPlayer(contentsOf: soundURL)
            player.numberOfLoops = -1 // 無限にループ再生
            player.prepareToPlay()
            player.play()
            
            // 再生中のプレイヤーとして保存
            audioPlayers[fileName] = player
            print("\(fileName) を再生します")
        } catch {
            print("サウンドの再生に失敗しました: \(error.localizedDescription)")
        }
    }
    
    // 全てのサウンドを停止するメソッド
    func stopAllSounds() {
        print("全てのサウンドを停止します")
        for player in audioPlayers.values {
            player.stop()
        }
        // 管理リストを空にする
        audioPlayers.removeAll()
    }
}
