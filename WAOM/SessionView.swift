import SwiftUI

struct SessionView: View {
    @EnvironmentObject var manager: ConnectivityManager
    @State private var playBreathingSound = false
    @State private var playHeartbeatSound = false
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [.blue.opacity(0.3), .purple.opacity(0.5)], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            
            VStack(spacing: 20) {
                Spacer()
                Text(manager.myNoteName)
                    .font(.system(size: 100, weight: .bold))
                    .foregroundColor(.white.opacity(0.8))
                    .padding()
                Spacer()
                
                if manager.appState == .sessionAsHost {
                    HStack(spacing: 15) {
                        Button("C Major") { manager.sendChord(name: "C Major") }
                        Button("G Major") { manager.sendChord(name: "G Major") }
                        Button("A Minor") { manager.sendChord(name: "A Minor") }
                    }
                    .buttonStyle(.bordered)
                    .tint(.white)
                    .padding(.bottom, 30)
                }
                
                HStack(spacing: 30) {
                    Toggle(isOn: $playBreathingSound) { Image(systemName: "wind").font(.title) }
                        .onChange(of: playBreathingSound) { manager.toggleSound(type: .breathing, isOn: $0) }
                    
                    Toggle(isOn: $playHeartbeatSound) { Image(systemName: "heart").font(.title) }
                        .onChange(of: playHeartbeatSound) { manager.toggleSound(type: .heartbeat, isOn: $0) }
                }
                .foregroundColor(.white)
                .toggleStyle(.button)
                .padding()
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))

                Button("LEAVE") { manager.leaveSession() }
                    .tint(.red)
                    .buttonStyle(.bordered)
                    .padding(.top, 30)
                
                Spacer().frame(height: 50)
            }
        }
    }
}

#Preview {
    SessionView()
        .environmentObject(ConnectivityManager())
}
