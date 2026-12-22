import IETF_RFC_4648
import Testing

@Suite struct `IETF.RFC.4648+Validation Tests` {
    @Test(arguments: [
        "", "Zg==", "Zm8=", "Zm9v", "Zm9vYg==", "Zm9vYmE=", "Zm9vYmFy", "Zm9v\nYmFy", "Zm9v YmFy", "Zm9v\tYmFy",
        "VGhlIHF1aWNrIGJyb3duIGZveCBqdW1wcyBvdmVyIHRoZSBsYXp5IGRvZw==",
    ])
    func `Base64 text is valid, also with whitespace`(text: String) {
        #expect(IETF.RFC.`4648`.Base64.isValid(text))
        #expect(text.base64.isValid)
    }

    @Test(arguments: ["!@#$", "Zm9", "====", "Z!9v", "Zm9v===", "Zm9v🚀", "!!!!"])
    func `text that is not Base64 is invalid`(text: String) {
        #expect(IETF.RFC.`4648`.Base64.isValid(text) == false)
        #expect(text.base64.isValid == false)
    }

    @Test(arguments: ["", "Zg", "Zm8", "Zm9v", "Zm9vYg", "Zm9vYmE", "Zm9vYmFy", "A-B_"])
    func `Base64URL text is valid without padding`(text: String) {
        #expect(IETF.RFC.`4648`.Base64.URL.isValid(text))
        #expect(text.base64URL.isValid)
    }

    @Test(arguments: ["!@#$", "A+B/C"])
    func `the standard alphabet's plus and slash are invalid in Base64URL`(text: String) {
        #expect(IETF.RFC.`4648`.Base64.URL.isValid(text) == false)
        #expect(text.base64URL.isValid == false)
    }

    @Test(arguments: ["", "MZXW6===", "mzxw6===", "MzXw6===", "MZXW6YTBOI======", "JBSWY3DPEBLW64TMMQ======"])
    func `Base32 text is valid in any case`(text: String) {
        #expect(IETF.RFC.`4648`.Base32.isValid(text))
        #expect(text.base32.isValid)
    }

    @Test(arguments: ["189", "ABC!@#", "====", "MZXW6😀"])
    func `text that is not Base32 is invalid`(text: String) {
        #expect(IETF.RFC.`4648`.Base32.isValid(text) == false)
        #expect(text.base32.isValid == false)
    }

    @Test(arguments: ["", "CPNMU===", "cpnmu===", "CpNmU===", "CPNMUOJ1", "91IMOR3F41BMUSJCCG======"])
    func `Base32 with the extended hex alphabet is valid in any case`(text: String) {
        #expect(IETF.RFC.`4648`.Base32.Hex.isValid(text))
        #expect(text.base32Hex.isValid)
    }

    @Test(arguments: ["XYZ", "ABC!@#", "===="])
    func `text outside the extended hex alphabet is invalid`(text: String) {
        #expect(IETF.RFC.`4648`.Base32.Hex.isValid(text) == false)
        #expect(text.base32Hex.isValid == false)
    }

    @Test(arguments: ["", "00", "ff", "FF", "deadbeef", "DEADBEEF", "0xdeadbeef", "0xDEADBEEF", "0XDEADBEEF", "0123456789ABCDEF", "0123456789abcdef"])
    func `hex text is valid, with or without a prefix`(text: String) {
        #expect(IETF.RFC.`4648`.Base16.isValid(text))
        #expect(text.hex.isValid)
    }

    @Test(arguments: ["ghijk", "xyz", "fff", "!@#$", "dead你好"])
    func `text that is not hex is invalid`(text: String) {
        #expect(IETF.RFC.`4648`.Base16.isValid(text) == false)
        #expect(text.hex.isValid == false)
    }

    @Test func `a long text is judged as a short one is`() {
        #expect(IETF.RFC.`4648`.Base64.isValid(String(repeating: "Zm9vYmFy", count: 500)))
        #expect(IETF.RFC.`4648`.Base64.isValid(String(repeating: "!!!!", count: 500)) == false)
    }

    @Test(arguments: ["", "Zm9vYmFy", "Zm9", "!@#$", "MZXW6===", "189", "deadbeef", "0xdeadbeef", "ghijk", "fff"])
    func `text is valid exactly when it decodes`(text: String) {
        #expect(IETF.RFC.`4648`.Base64.isValid(text) == ([Byte](base64Encoded: text) != nil))
        #expect(IETF.RFC.`4648`.Base32.isValid(text) == ([Byte](base32Encoded: text) != nil))
        #expect(IETF.RFC.`4648`.Base16.isValid(text) == ([Byte](hexEncoded: text) != nil))
    }
}
