import Foundation

#if canImport(Darwin)
import Darwin
#endif

/// Jailbreak / privileged-install environment for the experimental on-device path.
/// This does not jailbreak a device. It only detects and probes an already unlocked phone.
@MainActor
final class JailbreakEnvironment: ObservableObject {
    enum InstallChannel: String {
        case unknown = "Unknown"
        case stockSideload = "Stock sideload"
        case trollStore = "TrollStore-class"
        case rootHide = "RootHide / rootless jb"
        case classicJailbreak = "Classic jailbreak"
    }

    @Published private(set) var isJailbroken: Bool
    @Published private(set) var channel: InstallChannel
    @Published private(set) var signals: [ProbeSignal]
    @Published private(set) var jitProbe: JITProbeResult
    @Published var forceDeveloperOverride: Bool {
        didSet { UserDefaults.standard.set(forceDeveloperOverride, forKey: Self.overrideKey) }
    }

    private static let overrideKey = "dd_jb_developer_override"

    struct ProbeSignal: Identifiable {
        let id = UUID()
        let title: String
        let present: Bool
        let detail: String
    }

    struct JITProbeResult {
        let writableExecutable: Bool
        let detail: String
    }

    var experimentalRuntimeUnlocked: Bool {
        isJailbroken || forceDeveloperOverride
    }

    init() {
        forceDeveloperOverride = UserDefaults.standard.bool(forKey: Self.overrideKey)
        let scan = Self.scan()
        isJailbroken = scan.isJailbroken
        channel = scan.channel
        signals = scan.signals
        jitProbe = Self.probeJIT()
    }

    func refresh() {
        let scan = Self.scan()
        isJailbroken = scan.isJailbroken
        channel = scan.channel
        signals = scan.signals
        jitProbe = Self.probeJIT()
    }

    private struct Scan {
        let isJailbroken: Bool
        let channel: InstallChannel
        let signals: [ProbeSignal]
    }

    private static func scan() -> Scan {
        var signals: [ProbeSignal] = []

        let paths: [(String, String)] = [
            ("/var/jb/.installed_dopamine", "Dopamine marker"),
            ("/var/jb/usr/bin/dpkg", "Rootless dpkg"),
            ("/var/jb/Library/dpkg", "Rootless dpkg db"),
            ("/usr/bin/dpkg", "Classic dpkg"),
            ("/Applications/Sileo.app", "Sileo"),
            ("/Applications/Cydia.app", "Cydia"),
            ("/Applications/Zebra.app", "Zebra"),
            ("/var/containers/Bundle/Application/.jbroot-", "jbroot marker prefix host"),
            ("/private/preboot", "preboot present"),
        ]

        for (path, title) in paths {
            let exists = FileManager.default.fileExists(atPath: path)
            signals.append(
                ProbeSignal(
                    title: title,
                    present: exists,
                    detail: path
                )
            )
        }

        let canWritePrivate: Bool = {
            let url = URL(fileURLWithPath: "/private/dd_jb_write_probe")
            do {
                try "dd".write(to: url, atomically: true, encoding: .utf8)
                try? FileManager.default.removeItem(at: url)
                return true
            } catch {
                return false
            }
        }()
        signals.append(
            ProbeSignal(
                title: "Writable /private",
                present: canWritePrivate,
                detail: canWritePrivate ? "Elevated filesystem access" : "Sandboxed (expected on stock)"
            )
        )

        let hitCount = signals.filter(\.present).count
        let isJB = hitCount > 0 || canWritePrivate

        let channel: InstallChannel
        if signals.contains(where: { $0.detail.contains("/var/jb") && $0.present }) {
            channel = .rootHide
        } else if signals.contains(where: { ($0.title == "Cydia" || $0.title == "Sileo") && $0.present }) {
            channel = .classicJailbreak
        } else if isJB {
            channel = .trollStore
        } else {
            channel = .stockSideload
        }

        return Scan(isJailbroken: isJB, channel: channel, signals: signals)
    }

    /// Best-effort RWX mapping probe. On stock iOS this fails. On jb/TrollStore with
    /// `dynamic-codesigning` (or equivalent) it may succeed — required for FEX-style JIT later.
    private static func probeJIT() -> JITProbeResult {
        #if canImport(Darwin)
        let size = 4096
        let ptr = mmap(
            nil,
            size,
            PROT_READ | PROT_WRITE | PROT_EXEC,
            MAP_PRIVATE | MAP_ANON,
            -1,
            0
        )
        if ptr == MAP_FAILED {
            return JITProbeResult(
                writableExecutable: false,
                detail: "mmap RWX failed — need jailbreak + dynamic-codesigning entitlement"
            )
        }
        munmap(ptr, size)
        return JITProbeResult(
            writableExecutable: true,
            detail: "mmap RWX succeeded — JIT-capable mapping available"
        )
        #else
        return JITProbeResult(writableExecutable: false, detail: "Darwin unavailable")
        #endif
    }
}
