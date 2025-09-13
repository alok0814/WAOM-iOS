import SwiftUI

struct ContentView: View {
    @EnvironmentObject var manager: ConnectivityManager
    
    var body: some View {
        // managerのappStateの値によって表示する画面を切り替える
        switch manager.appState {
        case .home:
            // ホーム画面を表示
            homeView
        
        // ▼ ここを修正しました ▼
        // .sessionAsHost または .sessionAsGuest の場合に
        case .sessionAsHost, .sessionAsGuest:
            // セッション画面を表示
            SessionView()
        }
    }
    
    // ホーム画面のUI部分
    var homeView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Text("WAOM")
                .font(.system(size: 80, weight: .bold))
                .foregroundColor(.gray)
            
            Text("ॐ")
                .font(.system(size: 40))
                .foregroundColor(.gray.opacity(0.7))
            
            Spacer()
            
            Button(action: {
                manager.startHosting()
            }) {
                Text("CREATE SESSION")
                    .fontWeight(.bold)
                    .font(.title)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            
            Button(action: {
                manager.startBrowsing()
            }) {
                Text("JOIN SESSION")
                    .fontWeight(.bold)
                    .font(.title)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            
            Spacer().frame(height: 50)
        }
        .padding()
    }
}

#Preview {
    ContentView()
        .environmentObject(ConnectivityManager())
}
