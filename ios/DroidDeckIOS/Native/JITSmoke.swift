import Foundation

@_silgen_name("dd_jit_smoke_test")
func dd_jit_smoke_test() -> Int32

@_silgen_name("dd_jit_smoke_expected")
func dd_jit_smoke_expected() -> Int32

enum JITSmoke {
    enum Result: Equatable {
        case passed
        case mmapFailed
        case wrongResult
        case unsupportedArch

        var ok: Bool { self == .passed }

        var detail: String {
            switch self {
            case .passed:
                return "RWX JIT trampoline returned \(dd_jit_smoke_expected()) — local execution works on this device."
            case .mmapFailed:
                return "mmap RWX failed — re-sign with jailbreak entitlements (dynamic-codesigning) / TrollStore."
            case .wrongResult:
                return "JIT page ran but returned an unexpected value."
            case .unsupportedArch:
                return "JIT smoke test only runs on arm64 iPhone hardware."
            }
        }
    }

    static func run() -> Result {
        switch dd_jit_smoke_test() {
        case 0: return .passed
        case -1: return .mmapFailed
        case 1: return .wrongResult
        default: return .unsupportedArch
        }
    }
}
