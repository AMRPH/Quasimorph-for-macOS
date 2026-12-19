import AppKit
import CryptoKit
import ImageIO
import UniformTypeIdentifiers
import XCTest
@testable import QuasimorphBuilder

final class SteamIconTests: XCTestCase {
    func testChecksDigestAndSelectsLargestTransparentFrame() throws {
        // Use generated frames so the test needs neither Steam nor game artwork.
        let data = NSMutableData()
        let destination = try XCTUnwrap(
            CGImageDestinationCreateWithData(data, UTType.tiff.identifier as CFString, 3, nil)
        )
        for size in [16, 64, 32] {
            let context = try XCTUnwrap(CGContext(
                data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ))
            context.clear(CGRect(x: 0, y: 0, width: size, height: size))
            CGImageDestinationAddImage(destination, try XCTUnwrap(context.makeImage()), nil)
        }
        XCTAssertTrue(CGImageDestinationFinalize(destination))

        let bytes = data as Data
        let digest = Insecure.SHA1.hash(data: bytes).map { String(format: "%02x", $0) }.joined()
        XCTAssertNil(SteamIcon.verifiedImage(from: bytes, expectedSHA1: String(repeating: "0", count: 40)))
        let image = try XCTUnwrap(SteamIcon.verifiedImage(from: bytes, expectedSHA1: digest))
        XCTAssertEqual(image.width, 64)
        XCTAssertEqual(image.height, 64)
        XCTAssertEqual(NSBitmapImageRep(cgImage: image).colorAt(x: 0, y: 0)?.alphaComponent, 0)
    }
}
