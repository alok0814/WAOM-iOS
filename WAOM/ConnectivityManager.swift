import SwiftUI
import MultipeerConnectivity

enum AppState {
    case home
    case sessionAsHost
    case sessionAsGuest
}

struct ChordMessage: Codable {
    let chordName: String
}

class ConnectivityManager: NSObject, ObservableObject, MCSessionDelegate, MCNearbyServiceAdvertiserDelegate, MCNearbyServiceBrowserDelegate {
    
    @Published var appState: AppState = .home
    
    private let audioManager = AudioManager()
    private let chords: [String: [String]] = [
        "C Major": ["C4.wav", "E4.wav", "G4.wav"],
        "G Major": ["G4.wav", "B4.wav", "D4.wav"],
        "A Minor": ["A4.wav", "C4.wav", "E4.wav"]
    ]
    
    private let serviceType = "waom-session"
    private let myPeerID = MCPeerID(displayName: UIDevice.current.name)
    private var session: MCSession!
    private var serviceAdvertiser: MCNearbyServiceAdvertiser!
    private var serviceBrowser: MCNearbyServiceBrowser!
    
    override init() {
        super.init()
        session = MCSession(peer: myPeerID, securityIdentity: nil, encryptionPreference: .required)
        session.delegate = self
    }
    
    // MARK: - Public Methods
    
    func startHosting() {
        serviceAdvertiser = MCNearbyServiceAdvertiser(peer: myPeerID, discoveryInfo: nil, serviceType: serviceType)
        serviceAdvertiser.delegate = self
        serviceAdvertiser.startAdvertisingPeer()
        appState = .sessionAsHost
    }
    
    func startBrowsing() {
        serviceBrowser = MCNearbyServiceBrowser(peer: myPeerID, serviceType: serviceType)
        serviceBrowser.delegate = self
        serviceBrowser.startBrowsingForPeers()
        appState = .sessionAsGuest
    }
    
    func leaveSession() {
        sendChord(name: "STOP", isLeaving: true)
        audioManager.stopAllSounds()
        serviceAdvertiser?.stopAdvertisingPeer()
        serviceBrowser?.stopBrowsingForPeers()
        session.disconnect()
        appState = .home
    }

    func sendChord(name: String, isLeaving: Bool = false) {
        if !isLeaving {
            playChord(name: name)
        }
        guard !session.connectedPeers.isEmpty else { return }
        let message = ChordMessage(chordName: name)
        do {
            let data = try JSONEncoder().encode(message)
            try session.send(data, toPeers: session.connectedPeers, with: .reliable)
            if !isLeaving { print("\(name) を送信しました") }
        } catch {
            print("データの送信に失敗しました: \(error.localizedDescription)")
        }
    }
    
    private func playChord(name: String) {
        if name == "STOP" {
            audioManager.stopAllSounds()
            return
        }
        audioManager.stopAllSounds()
        guard let notes = chords[name] else { return }
        let allPeers = ([myPeerID] + session.connectedPeers).sorted { $0.hash < $1.hash }
        if let myIndex = allPeers.firstIndex(of: myPeerID) {
            let noteToPlay = notes[myIndex % notes.count]
            audioManager.playSound(named: noteToPlay)
        }
    }
    
    // MARK: - MCSessionDelegate Methods
    
    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        DispatchQueue.main.async {
            switch state {
            case .connected:
                print("接続完了: \(peerID.displayName)")
            case .connecting:
                print("接続中: \(peerID.displayName)")
            case .notConnected:
                print("接続解除: \(peerID.displayName)")
                if self.appState != .home {
                    self.audioManager.stopAllSounds()
                    self.appState = .home
                }
            @unknown default: break
            }
        }
    }
    
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        do {
            let receivedMessage = try JSONDecoder().decode(ChordMessage.self, from: data)
            DispatchQueue.main.async {
                self.playChord(name: receivedMessage.chordName)
            }
        } catch {}
    }
    
    // ▼▼▼ 以下、空ですが必須のメソッド群 ▼▼▼
    
    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {
        // このアプリでは使用しない
    }
    
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {
        // このアプリでは使用しない
    }
    
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {
        // このアプリでは使用しない
    }
    
    func session(_ session: MCSession, didReceiveCertificate certificate: [Any]?, fromPeer peerID: MCPeerID, certificateHandler: @escaping (Bool) -> Void) {
        // すべての証明書を信頼する
        certificateHandler(true)
    }
    
    // MARK: - MCNearbyServiceAdvertiserDelegate Methods
    
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        invitationHandler(true, self.session)
    }
    
    // MARK: - MCNearbyServiceBrowserDelegate Methods
    
    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String : String]?) {
        browser.invitePeer(peerID, to: self.session, withContext: nil, timeout: 10)
    }
    
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        // ピアを見失った時の処理
    }
}
