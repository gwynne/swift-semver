//===----------------------------------------------------------------------===//
//
// This source file is part of the swift-semver open source project
//
// Copyright (c) Gwynne Raskind
// Licensed under the MIT license
//
// See LICENSE.txt for license information
//
// SPDX-License-Identifier: MIT
//
//===----------------------------------------------------------------------===//
import Foundation
import Testing
import SwiftSemver

/// - Note: Most of the tests refer to productions found in the semver BNF grammar.
/// - Note: These tests depend heavily on the "strict" behavior of `SemanticVersion`'s `Equatable` conformance.
@Suite("SwiftSemver Tests")
struct SwiftSemverTests {
    @Test("Equality is Strict")
    func equalityIsStrict() throws {
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a"], buildMetadataIdentifiers: ["a"]) ==
                       SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a"], buildMetadataIdentifiers: ["a"]))

        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a", "b"], buildMetadataIdentifiers: ["a", "b"]) ==
                       SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a", "b"], buildMetadataIdentifiers: ["a", "b"]))
        
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a"], buildMetadataIdentifiers: ["a"]) !=
                          SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a"], buildMetadataIdentifiers: ["b"]))

        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a", "b"], buildMetadataIdentifiers: ["a", "b"]) !=
                          SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a", "b"], buildMetadataIdentifiers: ["a"]))

        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a", "b"], buildMetadataIdentifiers: ["a", "b"]) !=
                          SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a"], buildMetadataIdentifiers: ["a", "b"]))

        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a", "b"], buildMetadataIdentifiers: ["a", "b"]) !=
                          SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a", "b"], buildMetadataIdentifiers: ["b", "a"]))

        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a", "b"], buildMetadataIdentifiers: ["a", "b"]) !=
                          SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["b", "a"], buildMetadataIdentifiers: ["a", "b"]))
    }
    
    @Test("Parse Version")
    func parseVersion() throws {
        #expect(SemanticVersion("0.0.0") == SemanticVersion(0, 0, 0))

        #expect(SemanticVersion("0.0.1") == SemanticVersion(0, 0, 1))
        #expect(SemanticVersion("0.1.0") == SemanticVersion(0, 1, 0))
        #expect(SemanticVersion("0.1.1") == SemanticVersion(0, 1, 1))
        #expect(SemanticVersion("1.0.0") == SemanticVersion(1, 0, 0))
        #expect(SemanticVersion("1.0.1") == SemanticVersion(1, 0, 1))
        #expect(SemanticVersion("1.1.0") == SemanticVersion(1, 1, 0))
        #expect(SemanticVersion("1.1.1") == SemanticVersion(1, 1, 1))

        #expect(SemanticVersion("0.0.99999") == SemanticVersion(0, 0, 99999))
        #expect(SemanticVersion("0.99999.0") == SemanticVersion(0, 99999, 0))
        #expect(SemanticVersion("0.99999.99999") == SemanticVersion(0, 99999, 99999))
        #expect(SemanticVersion("99999.0.0") == SemanticVersion(99999, 0, 0))
        #expect(SemanticVersion("99999.0.99999") == SemanticVersion(99999, 0, 99999))
        #expect(SemanticVersion("99999.99999.0") == SemanticVersion(99999, 99999, 0))
        #expect(SemanticVersion("99999.99999.99999") == SemanticVersion(99999, 99999, 99999))
        
        #expect(SemanticVersion("01.02.03") == SemanticVersion(1, 2, 3))

        for badStr in [
            "", // empty
            "0", "0.0", "0.0.0.0", "1.2.3.4.5", // wrong # of components
            "-0.0.0", "0.-0.0", "0.0.-0", // negative values
            "0a.0.0", "0.0a.0", "0.0.0a", "a0.0.0", "0.a0.0", "0.0.a0", // non-numeric characters
            "a.1.2", "1.a.2", "1.2.a", // non-numeric components
            ".1.2.3", "1..2.3", "1.2..3", "1.2.3.", // extra dots
        ] {
            #expect(SemanticVersion("\(badStr)") == nil)
            #expect(SemanticVersion("\(badStr)-a") == nil)
            #expect(SemanticVersion("\(badStr)+b") == nil)
            #expect(SemanticVersion("\(badStr)-a+b") == nil)
        }
    }
    
    @Test("Parse Version with Pre-release")
    func parseVersionWithPreRelease() throws {
        #expect(SemanticVersion("1.2.3-dev") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["dev"]))
        #expect(SemanticVersion("1.2.3-dev1.dev2") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["dev1", "dev2"]))
        #expect(SemanticVersion("1.2.3-dev.1.more") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["dev", "1", "more"]))
        #expect(SemanticVersion("1.2.3-dev.1.2") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["dev", "1", "2"]))
        #expect(SemanticVersion("1.2.3-1.dev") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["1", "dev"]))
        #expect(SemanticVersion("1.2.3-dev-a") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["dev-a"]))
        #expect(SemanticVersion("1.2.3--dev") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["-dev"]))
        #expect(SemanticVersion("1.2.3-dev.0") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["dev", "0"]))
        #expect(SemanticVersion("1.2.3-dev.1") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["dev", "1"]))
        #expect(SemanticVersion("1.2.3-0") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["0"]))
        #expect(SemanticVersion("1.2.3-1") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["1"]))
        
        for badStr in [
            "1.2.3-!dev", "1.2.3-dev!", "1.2.3-d!ev", // non-letter characters
            "1.2.3-dev-!1", "1.2.3-dev-1!", "1.2.3-dev.!", // more non-letter characters
            "1.2.3-dev.01", "1.2.3-dev.00", // non-zero numeric starting with 0
        ] {
            #expect(SemanticVersion("\(badStr)") == nil)
            #expect(SemanticVersion("\(badStr)+b") == nil)
        }
    }
    
    @Test("Parse Version with Build")
    func parseVersionWithBuild() throws {
        #expect(SemanticVersion("1.2.3+dev") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["dev"]))
        #expect(SemanticVersion("1.2.3+dev1.dev2") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["dev1", "dev2"]))
        #expect(SemanticVersion("1.2.3+dev.1.more") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["dev", "1", "more"]))
        #expect(SemanticVersion("1.2.3+dev.1.2") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["dev", "1", "2"]))
        #expect(SemanticVersion("1.2.3+1.dev") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["1", "dev"]))
        #expect(SemanticVersion("1.2.3+dev-a") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["dev-a"]))
        #expect(SemanticVersion("1.2.3+-dev") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["-dev"]))
        #expect(SemanticVersion("1.2.3+dev.0") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["dev", "0"]))
        #expect(SemanticVersion("1.2.3+dev.01") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["dev", "01"]))

        for badStr in [
            "1.2.3+!dev", "1.2.3+dev!", "1.2.3+d!ev", // non-letter characters
            "1.2.3+dev-!1", "1.2.3+dev-1!", "1.2.3+dev.!",
        ] {
            #expect(SemanticVersion("\(badStr)") == nil)
        }
    }
    
    @Test("Parse Version with Pre-release and Build")
    func parseVersionWithPrereleaseAndBuild() throws {
        #expect(SemanticVersion("1.2.3-dev+dev") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["dev"], buildMetadataIdentifiers: ["dev"]))
        #expect(SemanticVersion("1.2.3-dev1.dev2+dev1.dev2") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["dev1", "dev2"], buildMetadataIdentifiers: ["dev1", "dev2"]))
        #expect(SemanticVersion("1.2.3-dev.1.more+dev.1.more") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["dev", "1", "more"], buildMetadataIdentifiers: ["dev", "1", "more"]))
        #expect(SemanticVersion("1.2.3-dev.1.2+dev.1.2") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["dev", "1", "2"], buildMetadataIdentifiers: ["dev", "1", "2"]))
        #expect(SemanticVersion("1.2.3-1.dev+1.dev") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["1", "dev"], buildMetadataIdentifiers: ["1", "dev"]))
        #expect(SemanticVersion("1.2.3-dev-a+dev-a") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["dev-a"], buildMetadataIdentifiers: ["dev-a"]))
        #expect(SemanticVersion("1.2.3--dev+-dev") == SemanticVersion(1, 2, 3, prereleaseIdentifiers: ["-dev"], buildMetadataIdentifiers: ["-dev"]))
    }
    
    @Test("Serialize Versions")
    func serializeVersions() throws {
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: [], buildMetadataIdentifiers: []).description == "1.0.0")
        #expect(SemanticVersion(1, 1, 0, prereleaseIdentifiers: [], buildMetadataIdentifiers: []).description == "1.1.0")
        #expect(SemanticVersion(1, 1, 1, prereleaseIdentifiers: [], buildMetadataIdentifiers: []).description == "1.1.1")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a"], buildMetadataIdentifiers: []).description == "1.0.0-a")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a", "b"], buildMetadataIdentifiers: []).description == "1.0.0-a.b")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["1", "a"], buildMetadataIdentifiers: []).description == "1.0.0-1.a")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["1"], buildMetadataIdentifiers: []).description == "1.0.0-1")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["a"]).description == "1.0.0+a")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["a", "b"]).description == "1.0.0+a.b")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["1", "a"]).description == "1.0.0+1.a")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["1"]).description == "1.0.0+1")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a"], buildMetadataIdentifiers: ["a"]).description == "1.0.0-a+a")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a", "b"], buildMetadataIdentifiers: ["a", "b"]).description == "1.0.0-a.b+a.b")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["1", "a"], buildMetadataIdentifiers: ["1", "a"]).description == "1.0.0-1.a+1.a")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["1"], buildMetadataIdentifiers: ["1"]).description == "1.0.0-1+1")
    }
    
    @Test("Version Debug Description")
    func versionDebugDescription() throws {
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: [], buildMetadataIdentifiers: []).debugDescription ==
                       "Version:{Major: 1 Minor: 0 Patch: 0 Prerelease identifiers: [] Build metadata identifiers: []}")
        #expect(SemanticVersion(1, 1, 0, prereleaseIdentifiers: [], buildMetadataIdentifiers: []).debugDescription ==
                       "Version:{Major: 1 Minor: 1 Patch: 0 Prerelease identifiers: [] Build metadata identifiers: []}")
        #expect(SemanticVersion(1, 1, 1, prereleaseIdentifiers: [], buildMetadataIdentifiers: []).debugDescription ==
                       "Version:{Major: 1 Minor: 1 Patch: 1 Prerelease identifiers: [] Build metadata identifiers: []}")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a"], buildMetadataIdentifiers: []).debugDescription ==
                       "Version:{Major: 1 Minor: 0 Patch: 0 Prerelease identifiers: [a] Build metadata identifiers: []}")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a", "b"], buildMetadataIdentifiers: []).debugDescription ==
                       "Version:{Major: 1 Minor: 0 Patch: 0 Prerelease identifiers: [a, b] Build metadata identifiers: []}")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["1", "a"], buildMetadataIdentifiers: []).debugDescription ==
                       "Version:{Major: 1 Minor: 0 Patch: 0 Prerelease identifiers: [1, a] Build metadata identifiers: []}")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["1"], buildMetadataIdentifiers: []).debugDescription ==
                       "Version:{Major: 1 Minor: 0 Patch: 0 Prerelease identifiers: [1] Build metadata identifiers: []}")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["a"]).debugDescription ==
                       "Version:{Major: 1 Minor: 0 Patch: 0 Prerelease identifiers: [] Build metadata identifiers: [a]}")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["a", "b"]).debugDescription ==
                       "Version:{Major: 1 Minor: 0 Patch: 0 Prerelease identifiers: [] Build metadata identifiers: [a, b]}")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["1", "a"]).debugDescription ==
                       "Version:{Major: 1 Minor: 0 Patch: 0 Prerelease identifiers: [] Build metadata identifiers: [1, a]}")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: [], buildMetadataIdentifiers: ["1"]).debugDescription ==
                       "Version:{Major: 1 Minor: 0 Patch: 0 Prerelease identifiers: [] Build metadata identifiers: [1]}")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a"], buildMetadataIdentifiers: ["a"]).debugDescription ==
                       "Version:{Major: 1 Minor: 0 Patch: 0 Prerelease identifiers: [a] Build metadata identifiers: [a]}")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["a", "b"], buildMetadataIdentifiers: ["a", "b"]).debugDescription ==
                       "Version:{Major: 1 Minor: 0 Patch: 0 Prerelease identifiers: [a, b] Build metadata identifiers: [a, b]}")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["1", "a"], buildMetadataIdentifiers: ["1", "a"]).debugDescription ==
                       "Version:{Major: 1 Minor: 0 Patch: 0 Prerelease identifiers: [1, a] Build metadata identifiers: [1, a]}")
        #expect(SemanticVersion(1, 0, 0, prereleaseIdentifiers: ["1"], buildMetadataIdentifiers: ["1"]).debugDescription ==
                       "Version:{Major: 1 Minor: 0 Patch: 0 Prerelease identifiers: [1] Build metadata identifiers: [1]}")
    }
    
    @Test("Precedence with Version Only")
    func precedenceWithVersionOnly() throws {
        // Comparable <
        #expect(SemanticVersion("0.0.0")! < SemanticVersion("0.0.1")!)
        #expect(SemanticVersion("0.0.0")! < SemanticVersion("0.1.0")!)
        #expect(SemanticVersion("0.0.1")! < SemanticVersion("0.1.0")!)
        #expect(SemanticVersion("0.0.0")! < SemanticVersion("1.0.0")!)
        #expect(SemanticVersion("0.0.1")! < SemanticVersion("1.0.0")!)
        #expect(SemanticVersion("0.1.0")! < SemanticVersion("1.0.0")!)
        
        // Comparable <=
        #expect(SemanticVersion("0.0.0")! <= SemanticVersion("0.0.1")!)
        #expect(SemanticVersion("0.0.0")! <= SemanticVersion("0.1.0")!)
        #expect(SemanticVersion("0.0.1")! <= SemanticVersion("0.1.0")!)
        #expect(SemanticVersion("0.0.0")! <= SemanticVersion("1.0.0")!)
        #expect(SemanticVersion("0.0.1")! <= SemanticVersion("1.0.0")!)
        #expect(SemanticVersion("0.1.0")! <= SemanticVersion("1.0.0")!)
        
        // Comparable >
        #expect(SemanticVersion("0.0.1")! > SemanticVersion("0.0.0")!)
        #expect(SemanticVersion("0.1.0")! > SemanticVersion("0.0.0")!)
        #expect(SemanticVersion("0.1.0")! > SemanticVersion("0.0.1")!)
        #expect(SemanticVersion("1.0.0")! > SemanticVersion("0.0.0")!)
        #expect(SemanticVersion("1.0.0")! > SemanticVersion("0.0.1")!)
        #expect(SemanticVersion("1.0.0")! > SemanticVersion("0.1.0")!)
        
        // Comparable >=
        #expect(SemanticVersion("0.0.1")! >= SemanticVersion("0.0.0")!)
        #expect(SemanticVersion("0.1.0")! >= SemanticVersion("0.0.0")!)
        #expect(SemanticVersion("0.1.0")! >= SemanticVersion("0.0.1")!)
        #expect(SemanticVersion("1.0.0")! >= SemanticVersion("0.0.0")!)
        #expect(SemanticVersion("1.0.0")! >= SemanticVersion("0.0.1")!)
        #expect(SemanticVersion("1.0.0")! >= SemanticVersion("0.1.0")!)
        
        // Comparable <= && >=
        #expect(SemanticVersion("0.0.0")! <= SemanticVersion("0.0.0")!)
        #expect(SemanticVersion("0.0.1")! <= SemanticVersion("0.0.1")!)
        #expect(SemanticVersion("0.1.0")! <= SemanticVersion("0.1.0")!)
        #expect(SemanticVersion("1.0.0")! <= SemanticVersion("1.0.0")!)
        #expect(SemanticVersion("0.0.0")! >= SemanticVersion("0.0.0")!)
        #expect(SemanticVersion("0.0.1")! >= SemanticVersion("0.0.1")!)
        #expect(SemanticVersion("0.1.0")! >= SemanticVersion("0.1.0")!)
        #expect(SemanticVersion("1.0.0")! >= SemanticVersion("1.0.0")!)
    }
    
    @Test("Precedence with Pre-release")
    func precedenceWithPreRelease() throws {
        // Rule 3: Major/minor/patch being equal, pre-release versions are always less than normal versions.
        #expect(SemanticVersion("1.0.0-rc.9")! < SemanticVersion("1.0.0")!)
        #expect(SemanticVersion("1.0.0-rc.9")! <= SemanticVersion("1.0.0")!)
        #expect(SemanticVersion("1.0.0")! > SemanticVersion("1.0.0-rc.9")!)
        #expect(SemanticVersion("1.0.0")! >= SemanticVersion("1.0.0-rc.9")!)
        
        // Rule 4.1: Numeric identifiers are compared numerically, not lexicographically.
        #expect(SemanticVersion("1.0.0-rc.2")! < SemanticVersion("1.0.0-rc.10")!)
        #expect(SemanticVersion("1.0.0-rc.2")! <= SemanticVersion("1.0.0-rc.10")!)
        #expect(SemanticVersion("1.0.0-rc.10")! > SemanticVersion("1.0.0-rc.2")!)
        #expect(SemanticVersion("1.0.0-rc.10")! >= SemanticVersion("1.0.0-rc.2")!)
        
        // Rule 4.2: Alphanumeric identifiers are compared lexicographically.
        #expect(SemanticVersion("1.0.0-alpha")! < SemanticVersion("1.0.0-beta")!)
        #expect(SemanticVersion("1.0.0-alpha")! <= SemanticVersion("1.0.0-beta")!)
        #expect(SemanticVersion("1.0.0-beta")! > SemanticVersion("1.0.0-alpha")!)
        #expect(SemanticVersion("1.0.0-beta")! >= SemanticVersion("1.0.0-alpha")!)
        
        // Rule 4.3: Numeric identifiers are always lower precedence than alphanumeric identifiers.
        #expect(SemanticVersion("1.0.0-10")! < SemanticVersion("1.0.0-a")!)
        #expect(SemanticVersion("1.0.0-10")! <= SemanticVersion("1.0.0-a")!)
        #expect(SemanticVersion("1.0.0-a")! > SemanticVersion("1.0.0-10")!)
        #expect(SemanticVersion("1.0.0-a")! >= SemanticVersion("1.0.0-10")!)
        
        // Rule 4.4: All preceeding identifiers being equal, a shorter set has lower precedence than a longer set.
        #expect(SemanticVersion("1.0.0-alpha.1")! < SemanticVersion("1.0.0-alpha.1.2")!)
        #expect(SemanticVersion("1.0.0-alpha.1")! <= SemanticVersion("1.0.0-alpha.1.2")!)
        #expect(SemanticVersion("1.0.0-alpha.1.2")! > SemanticVersion("1.0.0-alpha.1")!)
        #expect(SemanticVersion("1.0.0-alpha.1.2")! >= SemanticVersion("1.0.0-alpha.1")!)
        
        // Rule 1 corollary: Build metadata identifiers do not affect precedence.
        #expect(SemanticVersion("1.0.0-alpha.1+snafu")! <= SemanticVersion("1.0.0-alpha.1+fubar")!)
        #expect(SemanticVersion("1.0.0-alpha.1+snafu")! >= SemanticVersion("1.0.0-alpha.1+fubar")!)
        #expect(SemanticVersion("1.0.0-alpha.1+fubar")! <= SemanticVersion("1.0.0-alpha.1+snafu")!)
        #expect(SemanticVersion("1.0.0-alpha.1+fubar")! >= SemanticVersion("1.0.0-alpha.1+snafu")!)
    }
    
    @Test("Precedence Ordering")
    func precedenceOrdering() throws {
        // This is the sequence provided as an example of the precedence rules by the spec.
        var sequence = [
            "1.0.0-alpha",
            "1.0.0-alpha.1",
            "1.0.0-alpha.beta",
            "1.0.0-beta",
            "1.0.0-beta.2",
            "1.0.0-beta.11",
            "1.0.0-rc.1",
            "1.0.0",
        ].map { SemanticVersion($0)! }
        
        while let ver = sequence.popFirst() {
            sequence.forEach {
                #expect(ver < $0)
                #expect(ver <= $0)
                #expect($0 > ver)
                #expect($0 >= ver)
            }
        }
    }
    
    @Test("Codable Behavior")
    func codableBehavior() throws {
        let encoder = JSONEncoder(), decoder = JSONDecoder()
         
        let testVersion = try #require(SemanticVersion("1.2.3-4.alpha.5+a.b.c"))

        let json = String(decoding: try encoder.encode(testVersion), as: UTF8.self)
        #expect(json == "\"\(testVersion)\"")
        
        let result = try decoder.decode(SemanticVersion.self, from: Data(json.utf8))
        #expect(result.major == testVersion.major)
        #expect(result.minor == testVersion.minor)
        #expect(result.patch == testVersion.patch)
        #expect(result.prereleaseIdentifiers == testVersion.prereleaseIdentifiers)
        #expect(result.buildMetadataIdentifiers == testVersion.buildMetadataIdentifiers)

        let decodingError = #expect(throws: DecodingError.self) {
            try decoder.decode(SemanticVersion.self, from: Data("\"not a valid version string\"".utf8))
        }
        guard case .dataCorrupted(let context) = decodingError else {
            Issue.record("Expected DecodingError.dataCorrupted but got \(decodingError)")
            return
        }
        #expect(context.codingPath.isEmpty)
    }
}

fileprivate extension RangeReplaceableCollection {
    mutating func popFirst() -> Element? {
        guard !self.isEmpty else { return nil }
        return self.removeFirst()
    }
}
