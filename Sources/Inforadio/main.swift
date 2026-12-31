import SwiftUI
import AVFoundation
import AppKit

// Config: ~/Documents/inforadio/config.json
struct Config: Codable {
    var name: String
    var streamURL: String

    static let fallback = Config(
        name: "rbb24 Inforadio",
        streamURL: "https://dispatcher.rndfnk.com/rbb/inforadio/live/mp3/mid")

    static func load() -> Config {
        // Inside the sandbox, this folder is the app's own container (Data/Documents),
        // so the app can read it. Put config.json there; otherwise the fallback is used.
        guard let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return fallback
        }
        let path = docs.appendingPathComponent("config.json").path
        guard let data = FileManager.default.contents(atPath: path),
              let cfg = try? JSONDecoder().decode(Config.self, from: data) else { return fallback }
        return cfg
    }
}

struct Station {
    let name: String
    let url: String
}

final class Player: ObservableObject {
    let config = Config.load()
    // Berlin's URL comes from config.json; FR is fixed (Infomaniak HLS feed from inforadio.fr).
    lazy var stations: [Station] = [
        Station(name: "inforadio-Berlin", url: config.streamURL),
        Station(name: "inforadio-FR", url: "https://inforadio-1.radiohls.infomaniak.com/inforadio-1/manifest.m3u8"),
    ]
    @Published var stationIndex = 0
    @Published var isPlaying = false
    @Published var volume: Double = 0.8 { didSet { player?.volume = Float(volume) } }
    private var player: AVPlayer?

    var currentName: String { stations[stationIndex].name }

    func select(_ index: Int) {
        // Picking a station starts it straight away, replacing whatever was playing.
        stop()
        stationIndex = index
        play()
    }

    func play() {
        // Only HTTPS streams: refuse http://, file:// and anything else from the config file.
        guard let url = URL(string: stations[stationIndex].url), url.scheme?.lowercased() == "https" else { return }
        // Fresh item each time: a live stream must restart at "now", not resume a buffer.
        let p = AVPlayer(url: url)
        p.volume = Float(volume)
        p.play()
        player = p
        isPlaying = true
    }

    func stop() {
        player?.pause()
        player = nil
        isPlaying = false
    }

    func toggle() { isPlaying ? stop() : play() }
}

struct MenuView: View {
    @ObservedObject var player: Player

    var body: some View {
        Text(player.currentName)
        Button(player.isPlaying ? "Stop" : "Play") { player.toggle() }
            .keyboardShortcut(.space, modifiers: [])
        ForEach(Array(player.stations.enumerated()), id: \.offset) { index, station in
            Button((index == player.stationIndex ? "✓ " : "") + station.name) { player.select(index) }
        }
        Slider(value: $player.volume, in: 0...1) { Text("Volume") }
            .frame(width: 160)
        Divider()
        Button("Quit") { NSApplication.shared.terminate(nil) }
            .keyboardShortcut("q")
    }
}

struct InforadioApp: App {
    @StateObject private var player = Player()

    var body: some Scene {
        MenuBarExtra("Inforadio", systemImage: player.isPlaying ? "radio.fill" : "radio") {
            MenuView(player: player)
        }
        .menuBarExtraStyle(.menu)
    }
}

NSApplication.shared.setActivationPolicy(.accessory)
InforadioApp.main()
