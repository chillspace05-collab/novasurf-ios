import Foundation

/// Satu baris database proxy bulk, format:
///   host:port:username:password
/// contoh: 198.21.243.226:6361:kaaplktp:xvks1bho0usz
/// Juga diterima: user:pass@host:port dan host:port saja.
struct ProxyPoolEntry: Codable, Equatable, Identifiable {
    var id: UUID = UUID()
    var host: String
    var port: Int
    var username: String
    var password: String

    var display: String { "\(host):\(port)" }

    static func parseLine(_ line: String) -> ProxyPoolEntry? {
        var s = line.trimmingCharacters(in: .whitespaces)
        if s.isEmpty || s.hasPrefix("#") { return nil }
        if s.hasPrefix("http://") { s = String(s.dropFirst(7)) }
        if s.hasPrefix("https://") { s = String(s.dropFirst(8)) }
        // user:pass@host:port
        if let at = s.firstIndex(of: "@") {
            let auth = String(s[..<at]).split(separator: ":")
            let hostPort = String(s[s.index(after: at)...]).split(separator: ":")
            guard auth.count >= 2, hostPort.count == 2, let port = Int(hostPort[1]) else { return nil }
            return ProxyPoolEntry(host: String(hostPort[0]), port: port,
                                  username: String(auth[0]), password: auth.dropFirst().joined(separator: ":"))
        }
        let p = s.split(separator: ":", omittingEmptySubsequences: false).map(String.init)
        if p.count >= 4, let port = Int(p[1]) {
            return ProxyPoolEntry(host: p[0], port: port, username: p[2],
                                  password: p.dropFirst(3).joined(separator: ":"))
        }
        if p.count == 2, let port = Int(p[1]) {
            return ProxyPoolEntry(host: p[0], port: port, username: "", password: "")
        }
        return nil
    }

    static func parse(text: String) -> [ProxyPoolEntry] {
        text.components(separatedBy: .newlines).compactMap(parseLine)
    }
}
