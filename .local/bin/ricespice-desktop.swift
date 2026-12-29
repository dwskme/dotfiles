import AppKit
import SwiftUI
import ImageIO
import Darwin

// MARK: - Material 3 Palette
struct M3Palette: Codable, Equatable {
    var background: String = "#12140b"
    var surface: String = "#1e2116"
    var surface_low: String = "#1a1d13"
    var surface_high: String = "#292b20"
    var surface_highest: String = "#34362b"
    var on_surface: String = "#e3e4d3"
    var on_surface_variant: String = "#c5c9b0"
    var outline: String = "#8f937d"
    var outline_variant: String = "#454936"
    var primary: String = "#ffaed9"
    var on_primary: String = "#541a3f"
    var primary_container: String = "#6f3156"
    var on_primary_container: String = "#ffd8ea"
    var secondary: String = "#accfaf"
    var on_secondary: String = "#183720"
    var secondary_container: String = "#2f4e35"
    var on_secondary_container: String = "#c8ecca"
    var tertiary: String = "#b9cf8d"
    var on_tertiary: String = "#253504"
    var tertiary_container: String = "#3b4d19"
    var on_tertiary_container: String = "#d4eba7"
    var error: String = "#ffb4ab"

    static func load() -> M3Palette {
        let path = NSString(string: "~/.cache/ricespice/palette.json").expandingTildeInPath
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
              let p = try? JSONDecoder().decode(M3Palette.self, from: data) else {
            return M3Palette()
        }
        return p
    }
}

extension Color {
    init(hex: String, alpha: Double = 1.0) {
        let s = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var n: UInt64 = 0
        Scanner(string: s).scanHexInt64(&n)
        let r = Double((n >> 16) & 0xFF) / 255.0
        let g = Double((n >> 8) & 0xFF) / 255.0
        let b = Double(n & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

// MARK: - Fast Async Downscaled Image Loader (Zero Main-Thread Decoding)
final class ThumbnailCache {
    static let shared = ThumbnailCache()
    private let cache = NSCache<NSString, NSImage>()
    private let queue = DispatchQueue(label: "ricespice.thumbs", qos: .userInitiated, attributes: .concurrent)

    init() { cache.countLimit = 64 }

    func load(path: String, maxPixel: Int = 340, completion: @escaping (NSImage?) -> Void) {
        let key = "\(path)@\(maxPixel)" as NSString
        if let hit = cache.object(forKey: key) {
            completion(hit)
            return
        }
        queue.async { [weak self] in
            let url = URL(fileURLWithPath: path)
            let opts: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceThumbnailMaxPixelSize: maxPixel,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceShouldCacheImmediately: true,
            ]
            var result: NSImage? = nil
            if let src = CGImageSourceCreateWithURL(url as CFURL, nil),
               let cg = CGImageSourceCreateThumbnailAtIndex(src, 0, opts as CFDictionary) {
                result = NSImage(cgImage: cg, size: NSSize(width: cg.width, height: cg.height))
                self?.cache.setObject(result!, forKey: key)
            }
            DispatchQueue.main.async { completion(result) }
        }
    }
}

struct AsyncLocalThumb: View {
    let path: String
    let maxPixel: Int
    @State private var image: NSImage? = nil

    var body: some View {
        Group {
            if let image {
                Image(nsImage: image).resizable().scaledToFill()
            } else {
                Color.black.opacity(0.2)
            }
        }
        .onAppear { ThumbnailCache.shared.load(path: path, maxPixel: maxPixel) { image = $0 } }
        .onChange(of: path) { _, newPath in ThumbnailCache.shared.load(path: newPath, maxPixel: maxPixel) { image = $0 } }
    }
}

// MARK: - M3 Expressive Shapes
enum WidgetShapeKind: String, Codable, CaseIterable {
    case cookie, hexagon, flower, circle, squircle
    func next() -> WidgetShapeKind {
        let all = Self.allCases
        return all[((all.firstIndex(of: self) ?? 0) + 1) % all.count]
    }
    var label: String { rawValue.capitalized }
}

struct ScallopShape: Shape {
    var lobes: Int = 12
    var amplitude: CGFloat = 0.08
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let baseR = min(rect.width, rect.height) * 0.44
        var path = Path()
        let steps = 120
        for i in 0...steps {
            let t = (Double(i) / Double(steps)) * 2.0 * Double.pi
            let r = baseR * (1.0 + amplitude * CGFloat(cos(Double(lobes) * t)))
            let pt = CGPoint(x: center.x + r * CGFloat(cos(t)), y: center.y + r * CGFloat(sin(t)))
            if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()
        return path
    }
}

struct PolygonShape: Shape {
    var sides: Int = 6
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) * 0.46
        var path = Path()
        for i in 0..<sides {
            let a = (Double(i) / Double(sides)) * 2.0 * Double.pi - Double.pi / 2.0
            let pt = CGPoint(x: center.x + r * CGFloat(cos(a)), y: center.y + r * CGFloat(sin(a)))
            if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()
        return path
    }
}

struct AnyWidgetShape: Shape {
    let kind: WidgetShapeKind
    func path(in rect: CGRect) -> Path {
        switch kind {
        case .cookie: return ScallopShape(lobes: 12, amplitude: 0.075).path(in: rect)
        case .flower: return ScallopShape(lobes: 8, amplitude: 0.14).path(in: rect)
        case .hexagon: return PolygonShape(sides: 6).path(in: rect)
        case .circle: return Circle().path(in: rect.insetBy(dx: 4, dy: 4))
        case .squircle: return RoundedRectangle(cornerRadius: min(rect.width, rect.height) * 0.28, style: .continuous).path(in: rect.insetBy(dx: 6, dy: 6))
        }
    }
}

// MARK: - Layout & Models
struct PointData: Codable { var x: CGFloat; var y: CGFloat }

struct DesktopLayout: Codable {
    var positions: [String: PointData] = [:]
    var enabled: [String: Bool] = [
        "clock": true, "media": true, "profile": true, "stats": true,
        "cutout": true, "worldclock": true, "todo": true, "calendar": true,
    ]
    var clockShape: WidgetShapeKind = .cookie
    var cutoutShape: WidgetShapeKind = .flower
    var customCutoutPath: String = ""

    static let path = NSString(string: "~/.config/ricespice/layout.json").expandingTildeInPath
    static func load() -> DesktopLayout {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
              let l = try? JSONDecoder().decode(DesktopLayout.self, from: data) else { return DesktopLayout() }
        return l
    }
    func save() {
        try? FileManager.default.createDirectory(atPath: (Self.path as NSString).deletingLastPathComponent, withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(self) { try? data.write(to: URL(fileURLWithPath: Self.path)) }
    }
}

struct TodoItem: Codable, Identifiable, Equatable { var id: UUID = UUID(); var text: String; var done: Bool }
struct LyricLine: Equatable { let time: Double; let text: String }
struct NowPlayingInfo: Equatable { var title = ""; var artist = ""; var elapsed: Double = 0; var duration: Double = 0; var playing = false }
struct PresetInfo: Codable, Identifiable { var id: String { name }; var name: String; var description: String?; var wallpaper: String?; var mode: String?; var scheme: String?; var barProfile: String? }
struct WallhavenItem: Identifiable, Decodable { let id: String; let path: String; let thumbs: Thumbs; struct Thumbs: Decodable { let small: String; let large: String } }

func runShellAsync(_ cmd: String) {
    DispatchQueue.global(qos: .userInitiated).async {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/bash")
        p.arguments = ["-c", cmd]
        try? p.run()
    }
}

// MARK: - Isolated Stores (Zero Unnecessary Re-Renders)
final class ThemeStore: ObservableObject {
    @Published var palette: M3Palette = M3Palette.load()
    @Published var layout: DesktopLayout = DesktopLayout.load()
    @Published var currentWallpaper: String = ""
    @Published var currentMode: String = "dark"
    @Published var currentScheme: String = "scheme-tonal-spot"

    private let palettePath = NSString(string: "~/.cache/ricespice/palette.json").expandingTildeInPath
    private let statePath = NSString(string: "~/.config/ricespice/state.json").expandingTildeInPath
    private var lastMtime: Date = .distantPast
    var onLayoutChange: (() -> Void)?
    var onOpenSettings: (() -> Void)?

    init() {
        loadState()
        Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] _ in
            self?.checkPalette()
        }
    }

    private func checkPalette() {
        if let attrs = try? FileManager.default.attributesOfItem(atPath: palettePath),
           let mtime = attrs[.modificationDate] as? Date,
           mtime != lastMtime {
            lastMtime = mtime
            let next = M3Palette.load()
            loadState()
            if next != palette {
                withAnimation(.easeInOut(duration: 0.25)) { palette = next }
            }
        }
    }

    func loadState() {
        var w = ""
        if let data = try? Data(contentsOf: URL(fileURLWithPath: statePath)),
           let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            w = (obj["wallpaper"] as? String) ?? ""
            let m = (obj["mode"] as? String) ?? "dark"
            let s = (obj["scheme"] as? String) ?? "scheme-tonal-spot"
            if m != currentMode { currentMode = m }
            if s != currentScheme { currentScheme = s }
        }
        if let screen = NSScreen.main,
           let liveURL = NSWorkspace.shared.desktopImageURL(for: screen)?.path,
           !liveURL.isEmpty {
            w = liveURL
        }
        if w != currentWallpaper { currentWallpaper = w }
    }

    func setWidgetEnabled(_ key: String, _ on: Bool) { layout.enabled[key] = on; layout.save(); onLayoutChange?() }
    func cycleClockShape() { layout.clockShape = layout.clockShape.next(); layout.save() }
    func cycleCutoutShape() { layout.cutoutShape = layout.cutoutShape.next(); layout.save() }
    func resetLayout() { layout.positions = [:]; layout.save(); onLayoutChange?() }
}

final class ClockStore: ObservableObject {
    @Published var hour: Double = 0
    @Published var minute: Double = 0
    @Published var day: Int = 1
    @Published var monthTitle: String = ""
    @Published var weekDays: [Int] = []
    @Published var now: Date = Date()
    private let monthFmt: DateFormatter = { let f = DateFormatter(); f.dateFormat = "MMMM yyyy"; return f }()
    private var lastMinute: Int = -1

    init() {
        update(force: true)
        Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in self?.update(force: false) }
    }

    private func update(force: Bool) {
        let d = Date()
        let cal = Calendar.current
        let m = cal.component(.minute, from: d)
        guard force || m != lastMinute else { return }
        lastMinute = m
        now = d
        hour = Double(cal.component(.hour, from: d) % 12)
        minute = Double(m)
        day = cal.component(.day, from: d)
        monthTitle = monthFmt.string(from: d)
        weekDays = (-3...3).compactMap { cal.date(byAdding: .day, value: $0, to: d) }.map { cal.component(.day, from: $0) }
    }
}

final class StatsStore: ObservableObject {
    @Published var cpuPct: Int = 0
    @Published var ramPct: Int = 0
    @Published var diskPct: Int = 0
    @Published var weatherTemp: String = "--°C"
    @Published var weatherDesc: String = "Weather"
    @Published var uptime: String = "Up 0m"
    private var prevCPU: (UInt64, UInt64)? = nil

    init() {
        refreshStats()
        refreshWeather()
        Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in self?.refreshStats() }
        Timer.scheduledTimer(withTimeInterval: 900.0, repeats: true) { [weak self] _ in self?.refreshWeather() }
    }

    private func refreshStats() {
        var cpuInfo = host_cpu_load_info()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info>.size / MemoryLayout<integer_t>.size)
        if withUnsafeMutablePointer(to: &cpuInfo, { $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &count) } }) == KERN_SUCCESS {
            let active = UInt64(cpuInfo.cpu_ticks.0) + UInt64(cpuInfo.cpu_ticks.1) + UInt64(cpuInfo.cpu_ticks.3)
            let total = active + UInt64(cpuInfo.cpu_ticks.2)
            if let prev = prevCPU, total > prev.1 {
                let v = min(100, max(0, Int((Double(active - prev.0) / Double(total - prev.1)) * 100.0)))
                if v != cpuPct { cpuPct = v }
            }
            prevCPU = (active, total)
        }
        var vm = vm_statistics64()
        var vmCount = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)
        if withUnsafeMutablePointer(to: &vm, { $0.withMemoryRebound(to: integer_t.self, capacity: Int(vmCount)) { host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &vmCount) } }) == KERN_SUCCESS {
            let used = (UInt64(vm.active_count) + UInt64(vm.wire_count) + UInt64(vm.compressor_page_count)) * UInt64(vm_kernel_page_size)
            let totalMem = ProcessInfo.processInfo.physicalMemory
            if totalMem > 0 {
                let v = min(100, max(0, Int((Double(used) / Double(totalMem)) * 100.0)))
                if v != ramPct { ramPct = v }
            }
        }
        var st = statfs()
        if statfs("/", &st) == 0 {
            let total = Double(st.f_blocks) * Double(st.f_bsize), avail = Double(st.f_bavail) * Double(st.f_bsize)
            if total > 0 {
                let v = min(100, max(0, Int(((total - avail) / total) * 100.0)))
                if v != diskPct { diskPct = v }
            }
        }
        let up = Int(ProcessInfo.processInfo.systemUptime)
        let h = up / 3600, m = (up % 3600) / 60
        let upStr = h > 0 ? "Up \(h)h \(m)m" : "Up \(m)m"
        if upStr != uptime { uptime = upStr }
    }

    private func refreshWeather() {
        guard let url = URL(string: "https://wttr.in/?format=j1") else { return }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data, let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let cur = (obj["current_condition"] as? [[String: Any]])?.first else { return }
            let tempC = (cur["temp_C"] as? String) ?? "--"
            let desc = ((cur["weatherDesc"] as? [[String: Any]])?.first?["value"] as? String) ?? "Clear"
            DispatchQueue.main.async {
                self?.weatherTemp = "\(tempC)°C"
                self?.weatherDesc = desc
            }
        }.resume()
    }
}

final class MediaStore: ObservableObject {
    @Published var media = NowPlayingInfo()
    @Published var lyrics: [LyricLine] = []
    private var lastKey = ""

    init() {
        refresh()
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in self?.refresh() }
    }

    private func refresh() {
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let proc = Process()
            proc.executableURL = URL(fileURLWithPath: "/opt/homebrew/bin/nowplaying-cli")
            proc.arguments = ["get", "title", "artist", "elapsedTime", "duration", "playbackRate"]
            let pipe = Pipe()
            proc.standardOutput = pipe
            proc.standardError = Pipe()
            guard (try? proc.run()) != nil else { return }
            proc.waitUntilExit()
            let lines = (String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? "").components(separatedBy: .newlines)
            guard lines.count >= 5 else { return }
            let info = NowPlayingInfo(
                title: lines[0] == "null" ? "" : lines[0],
                artist: lines[1] == "null" ? "" : lines[1],
                elapsed: Double(lines[2]) ?? 0,
                duration: Double(lines[3]) ?? 0,
                playing: (Double(lines[4]) ?? 0) > 0
            )
            DispatchQueue.main.async {
                guard let self else { return }
                if info != self.media { self.media = info }
                let key = "\(info.artist)|\(info.title)"
                if !info.title.isEmpty && key != self.lastKey {
                    self.lastKey = key
                    self.fetchLyrics(title: info.title, artist: info.artist)
                }
            }
        }
    }

    private func fetchLyrics(title: String, artist: String) {
        let t = title.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let a = artist.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        guard let url = URL(string: "https://lrclib.net/api/get?track_name=\(t)&artist_name=\(a)") else { return }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data, let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let lrc = obj["syncedLyrics"] as? String else {
                DispatchQueue.main.async { self?.lyrics = [] }
                return
            }
            var parsed: [LyricLine] = []
            for raw in lrc.components(separatedBy: .newlines) {
                guard raw.hasPrefix("["), let close = raw.firstIndex(of: "]") else { continue }
                let parts = String(raw[raw.index(after: raw.startIndex)..<close]).split(separator: ":")
                guard parts.count == 2, let m = Double(parts[0]), let s = Double(parts[1]) else { continue }
                let text = String(raw[raw.index(after: close)...]).trimmingCharacters(in: .whitespaces)
                if !text.isEmpty { parsed.append(LyricLine(time: m * 60 + s, text: text)) }
            }
            DispatchQueue.main.async { self?.lyrics = parsed }
        }.resume()
    }
}

final class TodoStore: ObservableObject {
    @Published var todos: [TodoItem] = []
    private let path = NSString(string: "~/.config/ricespice/todos.json").expandingTildeInPath
    init() {
        if let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
           let items = try? JSONDecoder().decode([TodoItem].self, from: data) {
            todos = items
        } else {
            todos = [
                TodoItem(text: "Try wall to switch wallpaper", done: false),
                TodoItem(text: "Click gear icon for Settings", done: false),
                TodoItem(text: "Drag any widget anywhere", done: false),
            ]
            save()
        }
    }
    func add(_ text: String) { let t = text.trimmingCharacters(in: .whitespacesAndNewlines); guard !t.isEmpty else { return }; todos.insert(TodoItem(text: t, done: false), at: 0); save() }
    func toggle(_ id: UUID) { if let i = todos.firstIndex(where: { $0.id == id }) { todos[i].done.toggle(); save() } }
    func delete(_ id: UUID) { todos.removeAll { $0.id == id }; save() }
    private func save() {
        try? FileManager.default.createDirectory(atPath: (path as NSString).deletingLastPathComponent, withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(todos) { try? data.write(to: URL(fileURLWithPath: path)) }
    }
}

final class SettingsStore: ObservableObject {
    @Published var presets: [PresetInfo] = []
    @Published var localWalls: [String] = []
    @Published var wallhavenResults: [WallhavenItem] = []
    @Published var wallhavenLoading = false
    private let presetsDir = NSString(string: "~/.config/ricespice/presets").expandingTildeInPath

    func reload() {
        let fm = FileManager.default
        if let files = try? fm.contentsOfDirectory(atPath: presetsDir) {
            presets = files.sorted().compactMap { f in
                guard f.hasSuffix(".json"),
                      let d = try? Data(contentsOf: URL(fileURLWithPath: (presetsDir as NSString).appendingPathComponent(f))),
                      let p = try? JSONDecoder().decode(PresetInfo.self, from: d) else { return nil }
                return p
            }
        }
        let dir = NSString(string: "~/Pictures/Wallpaper").expandingTildeInPath
        let exts = Set(["png", "jpg", "jpeg", "webp"])
        if let files = try? fm.contentsOfDirectory(atPath: dir) {
            localWalls = files.sorted().compactMap { f in
                exts.contains((f as NSString).pathExtension.lowercased()) ? (dir as NSString).appendingPathComponent(f) : nil
            }
        }
    }

    func searchWallhaven(query: String, res: String) {
        wallhavenLoading = true
        let q = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let atLeast = res == "4K" ? "3840x2160" : (res == "2K" ? "2560x1440" : "1920x1080")
        guard let url = URL(string: "https://wallhaven.cc/api/v1/search?q=\(q)&atleast=\(atLeast)&purity=100&sorting=toplist") else { wallhavenLoading = false; return }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            struct Resp: Decodable { let data: [WallhavenItem] }
            let items = data.flatMap { try? JSONDecoder().decode(Resp.self, from: $0).data } ?? []
            DispatchQueue.main.async { self?.wallhavenResults = items; self?.wallhavenLoading = false }
        }.resume()
    }

    func downloadAndApply(_ item: WallhavenItem) {
        guard let url = URL(string: item.path) else { return }
        let dir = NSString(string: "~/Pictures/Wallpaper").expandingTildeInPath
        try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        let ext = (item.path as NSString).pathExtension.isEmpty ? "jpg" : (item.path as NSString).pathExtension
        let dest = (dir as NSString).appendingPathComponent("wallhaven-\(item.id).\(ext)")
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data else { return }
            try? data.write(to: URL(fileURLWithPath: dest))
            DispatchQueue.main.async {
                self?.reload()
                runShellAsync("~/.local/bin/wall \"\(dest)\"")
            }
        }.resume()
    }
}

// MARK: - Lightweight M3 Card (No Heavy Offscreen Blur/Shadow)
struct M3Card<Content: View>: View {
    let p: M3Palette
    var radius: CGFloat = 22
    @ViewBuilder let content: Content
    var body: some View {
        content
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Color(hex: p.surface, alpha: 0.92))
                    .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).stroke(Color(hex: p.outline_variant, alpha: 0.6), lineWidth: 1))
            )
    }
}

// MARK: - 8 Optimized Widgets
struct ClockWidgetView: View {
    @ObservedObject var theme: ThemeStore
    @ObservedObject var clock: ClockStore
    var body: some View {
        let p = theme.palette
        VStack(spacing: 8) {
            ZStack {
                AnyWidgetShape(kind: theme.layout.clockShape)
                    .fill(Color(hex: p.primary_container, alpha: 0.94))
                    .overlay(AnyWidgetShape(kind: theme.layout.clockShape).stroke(Color(hex: p.outline_variant, alpha: 0.6), lineWidth: 1.5))
                    .frame(width: 172, height: 172)
                Text("12").font(.system(size: 24, weight: .black, design: .rounded)).foregroundColor(Color(hex: p.on_primary_container, alpha: 0.24)).offset(y: -46)
                Text("3").font(.system(size: 24, weight: .black, design: .rounded)).foregroundColor(Color(hex: p.on_primary_container, alpha: 0.24)).offset(x: 48)
                Text("6").font(.system(size: 24, weight: .black, design: .rounded)).foregroundColor(Color(hex: p.on_primary_container, alpha: 0.24)).offset(y: 46)
                Text("9").font(.system(size: 24, weight: .black, design: .rounded)).foregroundColor(Color(hex: p.on_primary_container, alpha: 0.24)).offset(x: -48)
                Capsule().fill(Color(hex: p.tertiary)).frame(width: 8, height: 44).offset(y: -17).rotationEffect(.degrees((clock.hour + clock.minute / 60.0) * 30.0))
                Capsule().fill(Color(hex: p.primary)).frame(width: 6, height: 62).offset(y: -25).rotationEffect(.degrees(clock.minute * 6.0))
                Circle().fill(Color(hex: p.on_primary_container)).frame(width: 12, height: 12)
                Text(String(format: "%02d", clock.day))
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: p.on_primary))
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(Color(hex: p.primary)))
                    .offset(x: 60, y: 56)
            }
            .onTapGesture { theme.cycleClockShape() }
            Text("Keep 'er steady!")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundColor(Color(hex: p.on_surface))
                .padding(.horizontal, 12).padding(.vertical, 5)
                .background(Capsule().fill(Color(hex: p.surface_high, alpha: 0.94)))
        }
        .frame(width: 196, height: 216)
    }
}

struct MediaWidgetView: View {
    @ObservedObject var theme: ThemeStore
    @ObservedObject var media: MediaStore
    private var curIdx: Int {
        var idx = 0
        for (i, line) in media.lyrics.enumerated() where line.time <= media.media.elapsed { idx = i }
        return idx
    }
    var body: some View {
        let p = theme.palette
        M3Card(p: p) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color(hex: p.secondary_container)).frame(width: 46, height: 46)
                        Image(systemName: media.media.playing ? "waveform" : "music.note").font(.system(size: 19, weight: .semibold)).foregroundColor(Color(hex: p.on_secondary_container))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(media.media.title.isEmpty ? "Nothing Playing" : media.media.title).font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Color(hex: p.on_surface)).lineLimit(1)
                        Text(media.media.artist.isEmpty ? "Spotify / Browser audio" : media.media.artist).font(.system(size: 12, weight: .medium, design: .rounded)).foregroundColor(Color(hex: p.on_surface_variant)).lineLimit(1)
                    }
                    Spacer()
                }
                if !media.lyrics.isEmpty {
                    let cur = curIdx
                    VStack(alignment: .leading, spacing: 3) {
                        ForEach(max(0, cur - 1)..<min(media.lyrics.count, cur + 3), id: \.self) { i in
                            Text(media.lyrics[i].text)
                                .font(.system(size: i == cur ? 13 : 11, weight: i == cur ? .bold : .regular, design: .rounded))
                                .foregroundColor(Color(hex: i == cur ? p.primary : p.outline)).lineLimit(2)
                        }
                    }
                }
                if media.media.duration > 0 {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color(hex: p.surface_highest)).frame(height: 5)
                            Capsule().fill(Color(hex: p.primary)).frame(width: max(6, geo.size.width * CGFloat(min(1, media.media.elapsed / media.media.duration))), height: 5)
                        }
                    }.frame(height: 5)
                }
                HStack(spacing: 18) {
                    Spacer()
                    Button { runShellAsync("/opt/homebrew/bin/nowplaying-cli previous") } label: { Image(systemName: "backward.fill") }.buttonStyle(.plain).foregroundColor(Color(hex: p.on_surface_variant))
                    Button { runShellAsync("/opt/homebrew/bin/nowplaying-cli togglePlayPause") } label: {
                        Image(systemName: media.media.playing ? "pause.fill" : "play.fill")
                            .font(.system(size: 15, weight: .bold)).foregroundColor(Color(hex: p.on_primary))
                            .frame(width: 40, height: 40).background(AnyWidgetShape(kind: .cookie).fill(Color(hex: p.primary)))
                    }.buttonStyle(.plain)
                    Button { runShellAsync("/opt/homebrew/bin/nowplaying-cli next") } label: { Image(systemName: "forward.fill") }.buttonStyle(.plain).foregroundColor(Color(hex: p.on_surface_variant))
                    Spacer()
                }
            }
        }
        .frame(width: 276)
    }
}

struct ProfileWidgetView: View {
    @ObservedObject var theme: ThemeStore
    @ObservedObject var stats: StatsStore
    var body: some View {
        let p = theme.palette
        M3Card(p: p) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle().fill(Color(hex: p.primary_container)).frame(width: 44, height: 44)
                        Text(String(NSUserName().prefix(1)).uppercased()).font(.system(size: 19, weight: .bold, design: .rounded)).foregroundColor(Color(hex: p.on_primary_container))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(NSUserName())@mac").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Color(hex: p.on_surface))
                        Text("\(stats.uptime) · \(stats.weatherTemp) \(stats.weatherDesc)").font(.system(size: 11, weight: .medium, design: .rounded)).foregroundColor(Color(hex: p.on_surface_variant)).lineLimit(1)
                    }
                    Spacer()
                }
                HStack(spacing: 8) {
                    Button { runShellAsync("pmset displaysleepnow") } label: {
                        Label("Lock", systemImage: "lock.fill").font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(hex: p.on_primary)).frame(maxWidth: .infinity).frame(height: 30).background(Capsule().fill(Color(hex: p.primary)))
                    }.buttonStyle(.plain)
                    Button { theme.onOpenSettings?() } label: {
                        Image(systemName: "gearshape.fill").foregroundColor(Color(hex: p.on_surface)).frame(width: 32, height: 30).background(Circle().fill(Color(hex: p.surface_high)))
                    }.buttonStyle(.plain)
                    Button { runShellAsync("pmset sleepnow") } label: {
                        Image(systemName: "power").foregroundColor(Color(hex: p.on_surface)).frame(width: 32, height: 30).background(Circle().fill(Color(hex: p.surface_high)))
                    }.buttonStyle(.plain)
                }
            }
        }
        .frame(width: 260)
    }
}

struct StatsWidgetView: View {
    @ObservedObject var theme: ThemeStore
    @ObservedObject var stats: StatsStore
    var body: some View {
        let p = theme.palette
        HStack(spacing: 8) {
            tile("CPU", "\(stats.cpuPct)%", "waveform.path.ecg", p.primary_container, p.on_primary_container)
            tile("RAM", "\(stats.ramPct)%", "memorychip", p.secondary_container, p.on_secondary_container)
            tile("Disk", "\(stats.diskPct)%", "internaldrive", p.tertiary_container, p.on_tertiary_container)
        }
        .frame(width: 276)
        .onTapGesture { runShellAsync("open -a 'Activity Monitor'") }
    }
    private func tile(_ label: String, _ value: String, _ icon: String, _ bg: String, _ fg: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack { Spacer(); Image(systemName: icon).font(.system(size: 12, weight: .bold)).foregroundColor(Color(hex: fg)) }
            Text(value).font(.system(size: 18, weight: .bold, design: .rounded)).foregroundColor(Color(hex: fg))
            Text(label).font(.system(size: 11, weight: .semibold, design: .rounded)).foregroundColor(Color(hex: fg, alpha: 0.8))
        }
        .padding(11).frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color(hex: bg, alpha: 0.94)))
    }
}

struct CutoutWidgetView: View {
    @ObservedObject var theme: ThemeStore
    var body: some View {
        let imgPath = theme.layout.customCutoutPath.isEmpty ? theme.currentWallpaper : theme.layout.customCutoutPath
        Group {
            if !imgPath.isEmpty {
                AsyncLocalThumb(path: imgPath, maxPixel: 340)
                    .frame(width: 168, height: 168)
                    .clipShape(AnyWidgetShape(kind: theme.layout.cutoutShape))
            } else {
                AnyWidgetShape(kind: theme.layout.cutoutShape)
                    .fill(Color(hex: theme.palette.secondary_container))
                    .frame(width: 168, height: 168)
            }
        }
        .onTapGesture { theme.cycleCutoutShape() }
        .frame(width: 176, height: 176)
    }
}

struct WorldClockWidgetView: View {
    @ObservedObject var theme: ThemeStore
    @ObservedObject var clock: ClockStore
    private let zones = [("Tokyo", "Asia/Tokyo"), ("London", "Europe/London"), ("NY", "America/New_York")]
    var body: some View {
        let p = theme.palette
        M3Card(p: p) {
            HStack(spacing: 10) {
                ForEach(zones, id: \.0) { name, tzId in miniClock(name: name, tz: TimeZone(identifier: tzId) ?? .current, p: p) }
            }
        }.frame(width: 276)
    }
    private func miniClock(name: String, tz: TimeZone, p: M3Palette) -> some View {
        var cal = Calendar.current; cal.timeZone = tz
        let h = Double(cal.component(.hour, from: clock.now) % 12)
        let m = Double(cal.component(.minute, from: clock.now))
        return VStack(spacing: 5) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color(hex: p.surface_high)).frame(width: 64, height: 64)
                Capsule().fill(Color(hex: p.on_surface)).frame(width: 3, height: 17).offset(y: -6).rotationEffect(.degrees((h + m / 60.0) * 30.0))
                Capsule().fill(Color(hex: p.primary)).frame(width: 2.5, height: 22).offset(y: -9).rotationEffect(.degrees(m * 6.0))
                Circle().fill(Color(hex: p.primary)).frame(width: 5, height: 5)
            }
            Text(name).font(.system(size: 11, weight: .semibold, design: .rounded)).foregroundColor(Color(hex: p.on_surface_variant))
        }.frame(maxWidth: .infinity)
    }
}

struct TodoWidgetView: View {
    @ObservedObject var theme: ThemeStore
    @ObservedObject var todoStore: TodoStore
    @State private var draft = ""
    var body: some View {
        let p = theme.palette
        M3Card(p: p) {
            VStack(alignment: .leading, spacing: 8) {
                Text("To-Do").font(.system(size: 13, weight: .bold, design: .rounded)).foregroundColor(Color(hex: p.on_surface))
                HStack(spacing: 6) {
                    TextField("Add task...", text: $draft)
                        .textFieldStyle(.plain).font(.system(size: 12, design: .rounded)).foregroundColor(Color(hex: p.on_surface))
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: p.surface_high)))
                        .onSubmit { todoStore.add(draft); draft = "" }
                    Button { todoStore.add(draft); draft = "" } label: {
                        Image(systemName: "plus").font(.system(size: 12, weight: .bold)).foregroundColor(Color(hex: p.on_primary))
                            .frame(width: 26, height: 26).background(Circle().fill(Color(hex: p.primary)))
                    }.buttonStyle(.plain)
                }
                ForEach(todoStore.todos.prefix(5)) { item in
                    HStack(spacing: 8) {
                        Button { todoStore.toggle(item.id) } label: {
                            Image(systemName: item.done ? "checkmark.circle.fill" : "circle").foregroundColor(Color(hex: item.done ? p.primary : p.on_surface_variant))
                        }.buttonStyle(.plain)
                        Text(item.text).font(.system(size: 12, weight: .medium, design: .rounded)).strikethrough(item.done)
                            .foregroundColor(Color(hex: item.done ? p.outline : p.on_surface)).lineLimit(1)
                        Spacer()
                        Button { todoStore.delete(item.id) } label: { Image(systemName: "xmark").font(.system(size: 9, weight: .bold)).foregroundColor(Color(hex: p.outline)) }.buttonStyle(.plain)
                    }
                    .padding(.horizontal, 8).padding(.vertical, 5)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: p.surface_high, alpha: 0.85)))
                }
            }
        }.frame(width: 276)
    }
}

struct CalendarWidgetView: View {
    @ObservedObject var theme: ThemeStore
    @ObservedObject var clock: ClockStore
    private let days = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
    var body: some View {
        let p = theme.palette
        M3Card(p: p) {
            VStack(alignment: .leading, spacing: 8) {
                Text(clock.monthTitle).font(.system(size: 13, weight: .bold, design: .rounded)).foregroundColor(Color(hex: p.primary))
                HStack(spacing: 0) {
                    ForEach(days, id: \.self) { d in Text(d).font(.system(size: 10, weight: .semibold, design: .rounded)).foregroundColor(Color(hex: p.on_surface_variant)).frame(maxWidth: .infinity) }
                }
                HStack(spacing: 0) {
                    ForEach(clock.weekDays, id: \.self) { d in
                        let isToday = (d == clock.day)
                        Text("\(d)").font(.system(size: 12, weight: isToday ? .bold : .medium, design: .rounded))
                            .foregroundColor(Color(hex: isToday ? p.on_primary : p.on_surface))
                            .frame(width: 26, height: 26).background(Circle().fill(isToday ? Color(hex: p.primary) : .clear)).frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .frame(width: 260)
        .onTapGesture { runShellAsync("open -a Calendar") }
    }
}

// MARK: - Smooth 120Hz Settings GUI (Zero Timer Re-Renders)
struct SettingsDashboardView: View {
    @ObservedObject var theme: ThemeStore
    @ObservedObject var settings: SettingsStore
    @State private var tab = "quick"
    @State private var wallMode = "local"
    @State private var whQuery = "minimal anime"
    @State private var whRes = "2K"
    @State private var presetName = ""

    private let schemes = [
        ("scheme-tonal-spot", "Tonal Spot"), ("scheme-expressive", "Expressive"), ("scheme-vibrant", "Vibrant"),
        ("scheme-fidelity", "Fidelity"), ("scheme-monochrome", "Monochrome"), ("scheme-neutral", "Neutral"),
        ("scheme-rainbow", "Rainbow"), ("scheme-fruit-salad", "Fruit Salad"), ("scheme-content", "Content"),
    ]
    private let widgetNames = [
        ("clock", "Cookie Clock"), ("media", "Media & Lyrics"), ("profile", "User Profile"), ("stats", "CPU / RAM / Disk"),
        ("cutout", "Wallpaper Cutout"), ("worldclock", "World Clocks"), ("todo", "To-Do List"), ("calendar", "Calendar"),
    ]

    var body: some View {
        let p = theme.palette
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                Text("riceSpice").font(.system(size: 20, weight: .black, design: .rounded)).foregroundColor(Color(hex: p.primary)).padding(.bottom, 8)
                navBtn("quick", "sparkles", "Quick")
                navBtn("wallpapers", "photo.on.rectangle", "Wallpapers")
                navBtn("widgets", "square.grid.2x2", "Widgets")
                navBtn("presets", "paintpalette", "Presets")
                Spacer()
            }
            .padding(16).frame(width: 165).background(Color(hex: p.surface_low))

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if tab == "quick" { quickTab(p) }
                    else if tab == "wallpapers" { wallpapersTab(p) }
                    else if tab == "widgets" { widgetsTab(p) }
                    else { presetsTab(p) }
                }.padding(20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(hex: p.background))
        }
        .frame(width: 760, height: 500)
    }

    private func navBtn(_ id: String, _ icon: String, _ label: String) -> some View {
        let p = theme.palette
        let active = (tab == id)
        return Button { tab = id } label: {
            HStack(spacing: 10) {
                Image(systemName: icon).frame(width: 18)
                Text(label).font(.system(size: 13, weight: active ? .bold : .medium, design: .rounded))
                Spacer()
            }
            .foregroundColor(Color(hex: active ? p.on_primary_container : p.on_surface_variant))
            .padding(.horizontal, 12).padding(.vertical, 9)
            .background(Capsule().fill(active ? Color(hex: p.primary_container) : .clear))
        }.buttonStyle(.plain)
    }

    private func quickTab(_ p: M3Palette) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Wallpaper & Colors").font(.system(size: 18, weight: .bold, design: .rounded)).foregroundColor(Color(hex: p.on_surface))
            HStack(spacing: 10) {
                ForEach(["dark", "light"], id: \.self) { m in
                    Button { runShellAsync("~/.local/bin/wall --mode \(m)") } label: {
                        Label(m.capitalized, systemImage: m == "dark" ? "moon.fill" : "sun.max.fill")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: theme.currentMode == m ? p.on_primary : p.on_surface))
                            .frame(maxWidth: .infinity).frame(height: 40)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: theme.currentMode == m ? p.primary : p.surface)))
                    }.buttonStyle(.plain)
                }
            }
            Text("Material 3 Scheme").font(.system(size: 13, weight: .semibold, design: .rounded)).foregroundColor(Color(hex: p.on_surface_variant))
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(schemes, id: \.0) { id, label in
                    Button { runShellAsync("~/.local/bin/wall --scheme \(id)") } label: {
                        Text(label).font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(hex: theme.currentScheme == id ? p.on_primary_container : p.on_surface))
                            .frame(maxWidth: .infinity).frame(height: 36)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: theme.currentScheme == id ? p.primary_container : p.surface)))
                    }.buttonStyle(.plain)
                }
            }
        }
    }

    private func wallpapersTab(_ p: M3Palette) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Wallpapers").font(.system(size: 18, weight: .bold, design: .rounded)).foregroundColor(Color(hex: p.on_surface))
                Spacer()
                ForEach(["local", "wallhaven"], id: \.self) { m in
                    Button {
                        wallMode = m
                        if m == "wallhaven" && settings.wallhavenResults.isEmpty { settings.searchWallhaven(query: whQuery, res: whRes) }
                    } label: {
                        Text(m.capitalized).font(.system(size: 12, weight: .semibold))
                            .foregroundColor(Color(hex: wallMode == m ? p.on_primary : p.on_surface))
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(Capsule().fill(Color(hex: wallMode == m ? p.primary : p.surface)))
                    }.buttonStyle(.plain)
                }
            }
            if wallMode == "local" {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(settings.localWalls.prefix(24), id: \.self) { path in
                        Button { runShellAsync("~/.local/bin/wall \"\(path)\"") } label: {
                            AsyncLocalThumb(path: path, maxPixel: 260).frame(height: 90).clipped().cornerRadius(12)
                        }.buttonStyle(.plain)
                    }
                }
            } else {
                HStack(spacing: 8) {
                    TextField("Search Wallhaven...", text: $whQuery).textFieldStyle(.roundedBorder)
                        .onSubmit { settings.searchWallhaven(query: whQuery, res: whRes) }
                    Picker("", selection: $whRes) { Text("1080p").tag("1080p"); Text("2K").tag("2K"); Text("4K").tag("4K") }.frame(width: 80)
                    Button("Go") { settings.searchWallhaven(query: whQuery, res: whRes) }
                }
                if settings.wallhavenLoading {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 120)
                } else {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(settings.wallhavenResults.prefix(15)) { item in
                            Button { settings.downloadAndApply(item) } label: {
                                AsyncImage(url: URL(string: item.thumbs.small)) { img in img.resizable().scaledToFill() } placeholder: { Color(hex: p.surface) }
                                    .frame(height: 90).clipped().cornerRadius(12)
                            }.buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private func widgetsTab(_ p: M3Palette) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Desktop Widgets").font(.system(size: 18, weight: .bold, design: .rounded)).foregroundColor(Color(hex: p.on_surface))
            ForEach(widgetNames, id: \.0) { key, label in
                HStack {
                    Text(label).font(.system(size: 13, weight: .medium, design: .rounded)).foregroundColor(Color(hex: p.on_surface))
                    Spacer()
                    Toggle("", isOn: Binding(get: { theme.layout.enabled[key] ?? true }, set: { theme.setWidgetEnabled(key, $0) })).labelsHidden()
                }
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: p.surface)))
            }
            HStack(spacing: 10) {
                Button("Clock Shape: \(theme.layout.clockShape.label)") { theme.cycleClockShape() }
                Button("Cutout Shape: \(theme.layout.cutoutShape.label)") { theme.cycleCutoutShape() }
                Spacer()
                Button("Reset Layout") { theme.resetLayout() }
            }
        }
    }

    private func presetsTab(_ p: M3Palette) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Presets").font(.system(size: 18, weight: .bold, design: .rounded)).foregroundColor(Color(hex: p.on_surface))
            HStack(spacing: 8) {
                TextField("New preset name...", text: $presetName).textFieldStyle(.roundedBorder)
                Button("Save Current") {
                    let n = presetName.trimmingCharacters(in: .whitespaces)
                    if !n.isEmpty {
                        runShellAsync("~/.local/bin/ricespice preset save \"\(n)\"")
                        presetName = ""
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { settings.reload() }
                    }
                }
            }
            ForEach(settings.presets) { pr in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(pr.name).font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Color(hex: p.on_surface))
                        Text("\(pr.mode ?? "dark") · \(pr.scheme ?? "tonal-spot")").font(.system(size: 11, design: .rounded)).foregroundColor(Color(hex: p.on_surface_variant))
                    }
                    Spacer()
                    Button("Apply") { runShellAsync("~/.local/bin/ricespice preset apply \"\(pr.name)\"") }
                }
                .padding(12).background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: p.surface)))
            }
        }
    }
}

// MARK: - Keyable Borderless Desktop Window (Fixes TextField Focus)
final class KeyableBorderlessWindow: NSWindow {
    override var canBecomeKey: Bool { true }
}

final class DesktopAppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var widgetWindows: [String: NSWindow] = [:]
    private var settingsWindow: NSWindow?
    private let theme = ThemeStore()
    private let clock = ClockStore()
    private let stats = StatsStore()
    private let media = MediaStore()
    private let todos = TodoStore()
    private let settings = SettingsStore()
    private var sigSource: DispatchSourceSignal?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        theme.onLayoutChange = { [weak self] in self?.rebuildWidgets() }
        theme.onOpenSettings = { [weak self] in self?.showSettings() }
        rebuildWidgets()

        signal(SIGUSR1, SIG_IGN)
        let src = DispatchSource.makeSignalSource(signal: SIGUSR1, queue: .main)
        src.setEventHandler { [weak self] in self?.showSettings() }
        src.resume()
        sigSource = src
    }

    private func defaultPositions(for sf: NSRect) -> [String: NSPoint] {
        let top = sf.maxY - 64
        return [
            "clock":      NSPoint(x: sf.minX + 24,  y: top - 216),
            "profile":    NSPoint(x: sf.minX + 24,  y: top - 356),
            "cutout":     NSPoint(x: sf.minX + 24,  y: top - 548),
            "media":      NSPoint(x: sf.minX + 24,  y: top - 750),
            "stats":      NSPoint(x: sf.maxX - 300, y: top - 92),
            "calendar":   NSPoint(x: sf.maxX - 284, y: top - 212),
            "worldclock": NSPoint(x: sf.maxX - 300, y: top - 332),
            "todo":       NSPoint(x: sf.maxX - 300, y: top - 570),
        ]
    }

    private func makeWidgetWindow(id: String, origin: NSPoint, view: some View) -> NSWindow {
        let host = NSHostingView(rootView: view)
        host.layoutSubtreeIfNeeded()
        let win = KeyableBorderlessWindow(contentRect: NSRect(origin: origin, size: host.fittingSize), styleMask: [.borderless], backing: .buffered, defer: false)
        win.identifier = NSUserInterfaceItemIdentifier(id)
        win.isOpaque = false
        win.backgroundColor = .clear
        win.hasShadow = false
        win.isMovableByWindowBackground = true
        win.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
        win.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
        win.contentView = host
        win.delegate = self
        win.orderFrontRegardless()
        return win
    }

    private func rebuildWidgets() {
        for (_, w) in widgetWindows { w.orderOut(nil) }
        widgetWindows.removeAll()
        guard let sf = NSScreen.main?.frame else { return }
        let defaults = defaultPositions(for: sf)
        let views: [(String, AnyView)] = [
            ("clock", AnyView(ClockWidgetView(theme: theme, clock: clock))),
            ("media", AnyView(MediaWidgetView(theme: theme, media: media))),
            ("profile", AnyView(ProfileWidgetView(theme: theme, stats: stats))),
            ("stats", AnyView(StatsWidgetView(theme: theme, stats: stats))),
            ("cutout", AnyView(CutoutWidgetView(theme: theme))),
            ("worldclock", AnyView(WorldClockWidgetView(theme: theme, clock: clock))),
            ("todo", AnyView(TodoWidgetView(theme: theme, todoStore: todos))),
            ("calendar", AnyView(CalendarWidgetView(theme: theme, clock: clock))),
        ]
        for (id, view) in views {
            guard theme.layout.enabled[id] ?? true else { continue }
            let pt = theme.layout.positions[id].map { NSPoint(x: $0.x, y: $0.y) } ?? defaults[id] ?? NSPoint(x: 40, y: 400)
            widgetWindows[id] = makeWidgetWindow(id: id, origin: pt, view: view)
        }
    }

    func windowDidMove(_ notification: Notification) {
        guard let win = notification.object as? NSWindow,
              let id = win.identifier?.rawValue,
              widgetWindows[id] != nil else { return }
        theme.layout.positions[id] = PointData(x: win.frame.origin.x, y: win.frame.origin.y)
        theme.layout.save()
    }

    private func showSettings() {
        theme.loadState()
        settings.reload()
        if settingsWindow == nil {
            let win = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 760, height: 500),
                styleMask: [.titled, .closable, .fullSizeContentView],
                backing: .buffered, defer: false
            )
            win.title = "riceSpice Settings"
            win.titleVisibility = .hidden
            win.titlebarAppearsTransparent = true
            win.center()
            win.isReleasedWhenClosed = false
            win.contentView = NSHostingView(rootView: SettingsDashboardView(theme: theme, settings: settings))
            settingsWindow = win
        }
        settingsWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}

let app = NSApplication.shared
let delegate = DesktopAppDelegate()
app.delegate = delegate
app.run()
