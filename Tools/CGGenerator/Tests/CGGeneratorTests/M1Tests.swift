import Foundation
import XCTest
@testable import CGSpecCore

final class M1Tests: XCTestCase {
    private func root() -> URL {
        var root = URL(fileURLWithPath: #filePath)
        for _ in 0..<5 { root.deleteLastPathComponent() }
        return root
    }
    func testM1GeneratesRealContentDeterministically() throws {
        let first = try M1Generator.source(root: root())
        XCTAssertEqual(first, try M1Generator.source(root: root()))
        XCTAssertTrue(first.contains("static let initialCoins = 300"))
        XCTAssertTrue(first.contains("static let waveSpawns: [[Int]]"))
        XCTAssertTrue(first.contains("static let modelsImported = false"))
        XCTAssertTrue(first.contains("static let speciesIDsByTier"))
        XCTAssertLessThanOrEqual(first.utf8.count, 16384)
    }
    func testM1RejectsExternalAIAndArtworkClaims() throws {
        let doc = try String(contentsOf: root().appendingPathComponent(M1Spec.filename), encoding: .utf8)
        for name in ["externalAIAllowed","eligibleModelsImported"] {
            let modified = doc.replacingOccurrences(of: "\"\(name)\": false", with: "\"\(name)\": true")
            XCTAssertNotEqual(modified, doc)
            XCTAssertThrowsError(try M1Spec.parse(modified))
        }
    }
    func testM1RejectsChangedSourceTable() throws {
        let fm = FileManager.default
        let temp = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? fm.removeItem(at: temp) }
        try fm.createDirectory(at: temp.appendingPathComponent("CheeseGuardians/Resources"), withIntermediateDirectories: true)
        let source = root()
        try fm.copyItem(at: source.appendingPathComponent(M1Spec.filename), to: temp.appendingPathComponent(M1Spec.filename))
        let data = "CheeseGuardians/Resources/Data"
        try fm.copyItem(at: source.appendingPathComponent(data), to: temp.appendingPathComponent(data))
        let city = temp.appendingPathComponent(data).appendingPathComponent("City.json")
        var bytes = try Data(contentsOf: city)
        bytes.append(32)
        try bytes.write(to: city)
        XCTAssertThrowsError(try M1Generator.source(root: temp))
    }
}
