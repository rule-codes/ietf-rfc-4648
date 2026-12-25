import Foundation
import IETF_RFC_4648
import IETF_RFC_4648_Foundation_Integration
import Testing

@Suite struct `Data+RFC4648 Tests` {
    @Test(arguments: [("", "", ""), ("f", "Zg", "Zg=="), ("fo", "Zm8", "Zm8="), ("foobar", "Zm9vYmFy", "Zm9vYmFy")])
    func `data is written as Base64URL, padded unless asked otherwise`(input: String, unpadded: String, padded: String) {
        let data = Data(input.utf8)

        #expect(data.base64URLEncodedString() == padded)
        #expect(data.base64URLEncodedString(padding: .omitted) == unpadded)
        #expect(Data(base64URLEncoded: unpadded) == data)
        #expect(Data(base64URLEncoded: padded) == data)
    }

    @Test func `bytes outside the standard alphabet use the URL-safe one`() {
        let data = Data([0xFF, 0xFF, 0xFF])

        #expect(data.base64URLEncodedString() == "____")
        #expect(Data(base64URLEncoded: "____") == data)
        #expect(Data(base64URLEncoded: "Zg+A") == nil)
    }

    @Test(arguments: [("", "", ""), ("foo", "MZXW6===", "MZXW6"), ("foobar", "MZXW6YTBOI======", "MZXW6YTBOI")])
    func `data is written as Base32 and read back, in any case`(input: String, padded: String, unpadded: String) {
        let data = Data(input.utf8)

        #expect(data.base32EncodedString() == padded)
        #expect(data.base32EncodedString(padding: .omitted) == unpadded)
        #expect(Data(base32Encoded: padded) == data)
        #expect(Data(base32Encoded: padded.lowercased()) == data)
    }

    @Test(arguments: [("", "", ""), ("foo", "CPNMU===", "CPNMU"), ("foobar", "CPNMUOJ1E8======", "CPNMUOJ1E8")])
    func `data is written as Base32 with the extended hex alphabet and read back`(input: String, padded: String, unpadded: String) {
        let data = Data(input.utf8)

        #expect(data.base32HexEncodedString() == padded)
        #expect(data.base32HexEncodedString(padding: .omitted) == unpadded)
        #expect(Data(base32HexEncoded: padded) == data)
    }

    @Test func `data is written as uppercase hex unless asked otherwise and read back in any case`() {
        let data = Data([0xDE, 0xAD, 0xBE, 0xEF])

        #expect(data.hexEncodedString() == "DEADBEEF")
        #expect(data.hexEncodedString(case: .lower) == "deadbeef")
        #expect(Data(hexEncoded: "deadbeef") == data)
        #expect(Data(hexEncoded: "DEADBEEF") == data)
        #expect(Data(hexEncoded: "DeAdBeEf") == data)
        #expect(Data(hexEncoded: "") == Data())
        #expect(Data().hexEncodedString().isEmpty)
    }

    @Test func `text that is not the encoding is refused`() {
        #expect(Data(base64URLEncoded: "Zg/A") == nil)
        #expect(Data(base32Encoded: "189") == nil)
        #expect(Data(base32HexEncoded: "CPNMW===") == nil)
        #expect(Data(hexEncoded: "GHIJK") == nil)
        #expect(Data(hexEncoded: "fff") == nil)
        #expect(Data(base64URLEncoded: "é") == nil)
    }

    @Test func `every byte and a few thousand bytes survive a round trip`() {
        let data = Data((0..<4096).map { UInt8($0 % 256) })

        #expect(Data(base64URLEncoded: data.base64URLEncodedString()) == data)
        #expect(Data(base32Encoded: data.base32EncodedString()) == data)
        #expect(Data(base32HexEncoded: data.base32HexEncodedString()) == data)
        #expect(Data(hexEncoded: data.hexEncodedString()) == data)
    }

    @Test(arguments: [
        ("", ""), ("f", "66"), ("fo", "666F"), ("foo", "666F6F"), ("foob", "666F6F62"), ("fooba", "666F6F6261"), ("foobar", "666F6F626172"),
    ])
    func `data is written as the section 10 Base16 vectors`(input: String, upper: String) {
        #expect(Data(input.utf8).hexEncodedString() == upper)
        #expect(Data(input.utf8).hexEncodedString(case: .lower) == upper.lowercased())
    }
}
