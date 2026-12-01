import SwiftUI

struct ContentView: View {
    @EnvironmentObject var manager: ConnectivityManager
    
    var body: some View {
        switch manager.appState {
        case .home:
            homeView
        case .sessionAsHost, .sessionAsGuest:
            SessionView()
        }
    }
    
    var homeView: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("WAOM")
                .font(.system(size: 80, weight: .bold))
                .foregroundColor(.gray)
            Text("ॐ")
                .font(.system(size: 220))
                .foregroundColor(.gray.opacity(0.7))
            Spacer()
            
            Button(action: { manager.startHosting() }) {
                Text("CREATE SESSION")
                    .fontWeight(.bold).font(.title).padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue).foregroundColor(.white).cornerRadius(10)
            }
            
            Button(action: { manager.startBrowsing() }) {
                Text("JOIN SESSION")
                    .fontWeight(.bold).font(.title).padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.green).foregroundColor(.white).cornerRadius(10)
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
