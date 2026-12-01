import Foundation
import AVFoundation

enum SoundType: String {
    case chord
    case breathing
    case heartbeat
}

class AudioManager: NSObject, AVAudioPlayerDelegate {
    
    private(set) var audioPlayers: [SoundType: AVAudioPlayer] = [:]
    
    func startBreathingCycle() {
        guard audioPlayers[.breathing] == nil else { return }
        playSound(type: .breathing, fileName: "breath-in.mp3")
    }
    
    func playSound(type: SoundType, fileName: String) {
        stopSound(type: type)
        
        let soundName = fileName.split(separator: ".").first.map(String.init) ?? fileName
        let fileExtension = fileName.split(separator: ".").last.map(String.init) ?? "wav"
        
        guard let soundURL = Bundle.main.url(forResource: soundName, withExtension: fileExtension) else {
            print("\(fileName) が見つかりません")
            return
        }
        
        do {
            let player = try AVAudioPlayer(contentsOf: soundURL)
            player.delegate = self
            
            // ▼▼▼ ここからが音量調整のロジックです ▼▼▼
            
            // サウンドの種類によって音量を設定
            if type == .chord {
                // 和音の音量を少し下げる (約67%)
                player.volume = 0.67
            } else {
                // 呼吸音と心拍音は最大音量
                player.volume = 1.0
            }
            
            // ▲▲▲ ここまでが音量調整のロジックです ▲▲▲
            
            if type == .breathing {
                player.enableRate = true
                if fileName.contains("in") {
                    player.rate = 0.5
                } else if fileName.contains("out") {
                    player.rate = 0.375
                }
                player.numberOfLoops = 0
            } else {
                player.numberOfLoops = -1
            }
            
            player.prepareToPlay()
            player.play()
            
            audioPlayers[type] = player
            print("\(fileName) を再生します (Type: \(type.rawValue), Volume: \(player.volume))")
        } catch {
            print("再生エラー: \(error.localizedDescription)")
        }
    }
    
    func stopSound(type: SoundType) {
        audioPlayers[type]?.stop()
        audioPlayers[type] = nil
        print("\(type.rawValue) のサウンドを停止します")
    }

    func stopAllSounds() {
        print("全てのサウンドを停止します")
        audioPlayers.values.forEach { $0.stop() }
        audioPlayers.removeAll()
    }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if audioPlayers[.breathing] == player {
            if player.url?.lastPathComponent.contains("in") == true {
                playSound(type: .breathing, fileName: "breath-out.mp3")
            } else {
                playSound(type: .breathing, fileName: "breath-in.mp3")
            }
        }
    }
}
