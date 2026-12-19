import AppKit
import CryptoKit
import ImageIO

public enum SteamIcon {
    // Steam names the icon referenced by Quasimorph.url after its SHA-1.
    private static let iconID = "99f15b824525994217e30e33e9f71a91fe54a030"

    public static func applyIfAvailable(contents: URL) {
        let app = contents.deletingLastPathComponent()
        // Finder stores a custom folder or app icon in the resource fork of Icon\r.
        guard !FileManager.default.fileExists(atPath: app.appendingPathComponent("Icon\r").path) else {
            return
        }

        let url = contents.appendingPathComponent(
            "SharedSupport/prefix/drive_c/Program Files (x86)/Steam/steam/games/\(iconID).ico"
        )
        guard let data = try? Data(contentsOf: url),
              let image = verifiedImage(from: data, expectedSHA1: iconID) else {
            return
        }

        // A custom Finder icon keeps the original alpha outside the round logo.
        let icon = NSImage(cgImage: image, size: .zero)
        if NSWorkspace.shared.setIcon(icon, forFile: app.path, options: []) {
            NSWorkspace.shared.noteFileSystemChanged(app.path)
        }
    }

    static func verifiedImage(from data: Data, expectedSHA1: String) -> CGImage? {
        let digest = Insecure.SHA1.hash(data: data).map { String(format: "%02x", $0) }.joined()
        guard digest == expectedSHA1,
              let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            return nil
        }
        return (0..<CGImageSourceGetCount(source))
            .compactMap { CGImageSourceCreateImageAtIndex(source, $0, nil) }
            .max { $0.width * $0.height < $1.width * $1.height }
    }
}
