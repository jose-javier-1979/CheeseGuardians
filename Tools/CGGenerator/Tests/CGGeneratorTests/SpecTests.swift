import Foundation
import XCTest
@testable import CGSpecCore

final class SpecTests: XCTestCase {
    private func document() throws -> String {
        var root = URL(fileURLWithPath: #filePath)
        for _ in 0..<5 { root.deleteLastPathComponent() }
        return try String(contentsOf: root.appendingPathComponent(Spec.filename), encoding: .utf8)
    }

    private func assertRejects(_ from: String, _ to: String,
                               file: StaticString = #filePath, line: UInt = #line) throws {
        let original = try document()
        let altered = original.replacingOccurrences(of: from, with: to)
        XCTAssertNotEqual(original, altered, "Mutation must affect fixture.", file: file, line: line)
        XCTAssertThrowsError(try Spec.parse(altered), file: file, line: line)
    }

    func testRealApprovedSpecification() throws {
        let text = try document()
        let s = try Spec.parse(text)
        XCTAssertEqual(s.authorizedMilestone, "M0")
        XCTAssertEqual(s.catalog.cityAnimals, 306)
        XCTAssertEqual(s.catalog.guardianSpecies, 30)
        XCTAssertEqual(s.catalog.firstPlayableGuardianIDs, ["G07","G08","G09","G10","G11","G12"])
        XCTAssertEqual(s.reef.eventsPerWave, [7,10,13,24,13,20,19,24,22,26,22,39,34,39,39])
        XCTAssertEqual(s.reef.spawnEvents, 351)
        XCTAssertEqual(s.resources.sourceState, "notImported")
    }

    func testRejectsUnknownSchema() throws {
        try assertRejects("\"schemaVersion\": 1", "\"schemaVersion\": 2")
    }

    func testRejectsMissingRequiredField() throws {
        try assertRejects("  \"authorizedMilestone\": \"M0\",\n", "")
    }

    func testRejectsDuplicateKey() throws {
        try assertRejects("\"schemaVersion\": 1,", "\"schemaVersion\": 1, \"schemaVersion\": 1,")
    }

    func testRejectsDuplicateBlock() throws {
        let text = try document()
        XCTAssertThrowsError(try Spec.parse(text + "\n" + text))
    }

    func testRejectsMalformedJSON() throws {
        try assertRejects("\"schemaVersion\": 1,", "\"schemaVersion\": ,")
    }

    func testRejectsPathTraversal() throws {
        try assertRejects("\"generatedRoot\": \"CheeseGuardians/Generated\"", "\"generatedRoot\": \"../../tmp\"")
    }

    func testRejectsExternalAIAndLaterMilestones() throws {
        try assertRejects("\"externalAIAllowed\": false", "\"externalAIAllowed\": true")
        try assertRejects("\"authorizedMilestone\": \"M0\"", "\"authorizedMilestone\": \"M1\"")
    }

    func testRejectsIncorrectWaveTotal() throws {
        try assertRejects("\"spawnEvents\": 351", "\"spawnEvents\": 350")
    }

    func testDraftCanBeValidatedButNotGenerated() throws {
        let text = try document().replacingOccurrences(of: "\"state\": \"approved\"", with: "\"state\": \"draft\"")
            .replacingOccurrences(of: "\"authorizedMilestone\": \"M0\"", with: "\"authorizedMilestone\": null")
        let s = try Spec.parse(text)
        XCTAssertNil(s.authorizedMilestone)
        XCTAssertThrowsError(try ContentGenerator.source(from: s, input: Data(text.utf8)))
    }

    func testGenerationIsDeterministicAndUsesContract() throws {
        let text = try document()
        let s = try Spec.parse(text)
        let first = try ContentGenerator.source(from: s, input: Data(text.utf8))
        let second = try ContentGenerator.source(from: s, input: Data(text.utf8))
        XCTAssertEqual(first, second)
        XCTAssertTrue(first.contains("static let expectedAnimals = 306"))
        XCTAssertTrue(first.contains("static let expectedSpawns = 351"))
        XCTAssertTrue(first.contains("static let resourcesImported = false"))
        let changed = text.replacingOccurrences(of: "\"cityAnimals\": 306", with: "\"cityAnimals\": 307")
        let next = try ContentGenerator.source(from: Spec.parse(changed), input: Data(changed.utf8))
        XCTAssertTrue(next.contains("static let expectedAnimals = 307"))
        XCTAssertNotEqual(next, first)
    }

    func testWritesOnlyExpectedFileAndRejectsSymlink() throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? fm.removeItem(at: root) }
        let text = try document()
        let source = try ContentGenerator.source(from: Spec.parse(text), input: Data(text.utf8))
        let file = try ContentGenerator.write(source, root: root)
        XCTAssertEqual(file.lastPathComponent, ContentGenerator.outputFilename)
        XCTAssertEqual(try String(contentsOf: file, encoding: .utf8), source)
        try fm.removeItem(at: file)
        try fm.createSymbolicLink(at: file, withDestinationURL: root.appendingPathComponent("outside.swift"))
        XCTAssertThrowsError(try ContentGenerator.write(source, root: root))
        XCTAssertFalse(fm.fileExists(atPath: root.appendingPathComponent("outside.swift").path))
    }
}
