import Foundation
import CGSpecCore

do {
    let args = Array(CommandLine.arguments.dropFirst())
    guard args.count == 3, args[1] == "--root",
          ["--validate-spec", "--generate", "--generate-m1"].contains(args[0]) else {
        throw SpecError.invalid("Usage: cg-generator --validate-spec|--generate|--generate-m1 --root REPO")
    }
    let root = URL(fileURLWithPath: args[2], isDirectory: true).standardizedFileURL.resolvingSymlinksInPath()
    if args[0] == "--generate-m1" {
        let output = try M1Generator.write(root: root)
        print("CG_M1 generated \(output.lastPathComponent)")
        exit(0)
    }
    let sourceURL = root.appendingPathComponent(Spec.filename)
    guard (try? FileManager.default.destinationOfSymbolicLink(atPath: sourceURL.path)) == nil else {
        throw SpecError.invalid("Specification must not be a symlink.")
    }
    let data = try Data(contentsOf: sourceURL)
    guard data.count <= 256 * 1024, let markdown = String(data: data, encoding: .utf8) else {
        throw SpecError.invalid("Specification must be UTF-8 and at most 256 KiB.")
    }
    let spec = try Spec.parse(markdown)
    if args[0] == "--generate" {
        let code = try ContentGenerator.source(from: spec, input: data)
        let file = try ContentGenerator.write(code, root: root)
        print("CG_M0 generated \(file.lastPathComponent) from approved contract")
    } else {
        print("CG_M0 validated schema \(spec.schemaVersion), milestone \(spec.authorizedMilestone ?? "none")")
    }
} catch {
    let phase = CommandLine.arguments.contains("--generate-m1") ? "CG_M1" : "CG_M0"
    FileHandle.standardError.write(Data("\(phase) ERROR: \(String(reflecting: error))\n".utf8))
    exit(1)
}
