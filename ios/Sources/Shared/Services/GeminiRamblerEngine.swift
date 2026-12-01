import Foundation
#if canImport(UIKit)
import UIKit
#endif

public enum WritingToolStyle: String, CaseIterable, Identifiable {
    case tidyUp = "tidy_up"
    case proofread = "proofread"
    case friendly = "friendly"
    case casual = "casual"
    case professional = "professional"
    case concise = "concise"
    case rephrase = "rephrase"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .tidyUp: return "Tidy Up"
        case .proofread: return "Proofread"
        case .friendly: return "Friendly"
        case .casual: return "Casual"
        case .professional: return "Professional"
        case .concise: return "Shorten"
        case .rephrase: return "Rewrite"
        }
    }

    public var shortBadge: String {
        switch self {
        case .tidyUp: return "✨ Tidy"
        case .proofread: return "✓ Proofread"
        case .friendly: return "😊 Friendly"
        case .casual: return "💬 Casual"
        case .professional: return "💼 Pro"
        case .concise: return "✂️ Short"
        case .rephrase: return "🪄 Rewrite"
        }
    }

    fileprivate var geminiInstruction: String {
        switch self {
        case .tidyUp:
            return "Clean up spoken filler words, fix punctuation and capitalization, and preserve the exact meaning. Return ONLY the rewritten text."
        case .proofread:
            return "Fix all spelling, grammar, and punctuation errors while keeping the original voice and meaning. Return ONLY the corrected text."
        case .friendly:
            return "Rewrite in a warm, friendly, natural tone. Return ONLY the rewritten text."
        case .casual:
            return "Rewrite in a relaxed, casual everyday conversational tone. Return ONLY the rewritten text."
        case .professional:
            return "Rewrite in a clear, polite, professional tone suitable for work. Return ONLY the rewritten text."
        case .concise:
            return "Make this concise and direct without losing key information. Return ONLY the shortened text."
        case .rephrase:
            return "Rephrase cleanly so it reads smoothly and naturally while keeping the same meaning. Return ONLY the rephrased text."
        }
    }
}

public enum RamblerCommandAction: Equatable {
    case insert(String)
    case replaceDocument(String)
    case clearLastSentence
    case clearAll
    case undoLast
}

/// Conversational voice clean-up ("Gemini Rambler") & AI Writing Tools engine with Android-parity
/// thought correction, voice command parsing, UIKit spellchecking, and optional live Gemini API inference.
public enum GeminiRamblerEngine {
    private static let fillerPatterns: [String] = [
        #"\b(?:um+|uh+|ah+|er+|erm+|hmm+|uh-huh)\b[,\.]*"#,
        #"\byou know\b[,\.]*"#,
        #"\bi mean\b[,\.]*(?=\s+(?:we|i|it|they|you|that|the|this|my)\b)"#,
        #"\b(?:sort of|kind of)\b"#
    ]

    private static let quickFixes: [(String, String)] = [
        (#"\bi\b"#, "I"),
        (#"\bim\b"#, "I'm"),
        (#"\bi'm\b"#, "I'm"),
        (#"\bive\b"#, "I've"),
        (#"\bid\b"#, "I'd"),
        (#"\bill\b"#, "I'll"),
        (#"\bdont\b"#, "don't"),
        (#"\bcant\b"#, "can't"),
        (#"\bwont\b"#, "won't"),
        (#"\bdidnt\b"#, "didn't"),
        (#"\bdoesnt\b"#, "doesn't"),
        (#"\bisnt\b"#, "isn't"),
        (#"\barent\b"#, "aren't"),
        (#"\byoure\b"#, "you're"),
        (#"\bthats\b"#, "that's"),
        (#"\btheres\b"#, "there's"),
        (#"\bwere\b(?=\s+(?:going|ready|here|trying|doing))"#, "we're"),
        (#"\bteh\b"#, "the"),
        (#"\brecieve\b"#, "receive"),
        (#"\bseperate\b"#, "separate"),
        (#"\bdefinately\b"#, "definitely"),
        (#"\boccured\b"#, "occurred"),
        (#"\buntill\b"#, "until"),
        (#"\btommorow\b"#, "tomorrow"),
        (#"\bbeacuse\b"#, "because"),
        (#"\bwich\b"#, "which")
    ]

    /// Evaluates spoken utterance against existing context to mirror Android's GboardRamblerDictationRuntime.
    public static func resolveVoiceAction(_ raw: String, existingContext: String) -> RamblerCommandAction {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return .insert("") }
        let lower = trimmed.lowercased()

        if lower == "undo" || lower == "undo that" || lower == "revert" {
            return .undoLast
        }
        if lower == "clear" || lower == "clear all" || lower == "erase all" {
            return .clearAll
        }
        if lower == "delete that" || lower == "scratch that" || lower == "erase that" || lower == "remove that" {
            return .clearLastSentence
        }

        // Context rewrite commands ("make it sound friendly", "fix grammar", "replace X with Y")
        if !existingContext.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            if let replaced = applyContextVoiceEdit(command: trimmed, existingContext: existingContext) {
                return .replaceDocument(replaced)
            }
        }

        return .insert(processVoiceTranscript(trimmed))
    }

    private static func applyContextVoiceEdit(command: String, existingContext: String) -> String? {
        let lower = command.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        // Explicit replace X with Y / change X to Y
        let replacePatterns = [
            #"(?i)^(?:replace|change)\s+(.+?)\s+(?:with|to)\s+(.+)$"#
        ]
        for pat in replacePatterns {
            if let regex = try? NSRegularExpression(pattern: pat),
               let match = regex.firstMatch(in: command, range: NSRange(command.startIndex..., in: command)),
               match.numberOfRanges >= 3,
               let r1 = Range(match.range(at: 1), in: command),
               let r2 = Range(match.range(at: 2), in: command) {
                let target = String(command[r1]).trimmingCharacters(in: .whitespacesAndNewlines)
                let rep = String(command[r2]).trimmingCharacters(in: .whitespacesAndNewlines)
                if !target.isEmpty {
                    let edited = existingContext.replacingOccurrences(of: target, with: rep, options: [.caseInsensitive])
                    if edited != existingContext {
                        return edited
                    }
                }
            }
        }

        if lower.hasPrefix("make it all caps") || lower.hasPrefix("uppercase") || lower == "all caps" {
            return existingContext.uppercased()
        }
        if lower.hasPrefix("make it lowercase") || lower.hasPrefix("lowercase") {
            return existingContext.lowercased()
        }
        if lower.hasPrefix("capitalize") {
            return existingContext.capitalized
        }
        if lower.contains("make it sound friendly") || lower == "make it friendly" {
            return transform(existingContext, style: .friendly)
        }
        if lower.contains("make it casual") || lower == "make it sound casual" {
            return transform(existingContext, style: .casual)
        }
        if lower.contains("make it professional") || lower == "make it sound professional" {
            return transform(existingContext, style: .professional)
        }
        if lower.contains("make it shorter") || lower == "make it concise" || lower == "shorten it" {
            return transform(existingContext, style: .concise)
        }
        if lower.hasPrefix("fix grammar") || lower.hasPrefix("proofread") || lower.hasPrefix("fix spelling") {
            return transform(existingContext, style: .proofread)
        }
        if lower.hasPrefix("rewrite") || lower.hasPrefix("rephrase") {
            return transform(existingContext, style: .rephrase)
        }
        return nil
    }

    /// Processes spoken transcripts like Gemini Rambler: removes speech fillers, resolves mid-sentence self-corrections
    /// ("let's meet at 4 actually make it 5"), repairs punctuation, and executes trailing voice tone directives.
    public static func processVoiceTranscript(_ raw: String) -> String {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return "" }

        // 1. Mid-sentence spoken self-correction ("... 4, actually make it 5" / "... pizza, wait no pasta")
        text = resolveMidSentenceCorrections(text)

        // 2. Trailing spoken style directives
        var applyFriendly = false
        var applyCasual = false
        var applyProfessional = false
        var applyEmoji = false
        var applyConcise = false
        var applyAllCaps = false

        let lower = text.lowercased()
        let commandPhrases: [(String, () -> Void)] = [
            ("make it sound friendly", { applyFriendly = true }),
            ("make it friendly", { applyFriendly = true }),
            ("make it sound casual", { applyCasual = true }),
            ("make it casual", { applyCasual = true }),
            ("make it sound professional", { applyProfessional = true }),
            ("make it professional", { applyProfessional = true }),
            ("add some happy emoji", { applyEmoji = true }),
            ("add happy emoji", { applyEmoji = true }),
            ("add a happy emoji", { applyEmoji = true }),
            ("make it shorter", { applyConcise = true }),
            ("make it short", { applyConcise = true }),
            ("make it all caps", { applyAllCaps = true })
        ]
        for (phrase, action) in commandPhrases {
            if let range = text.range(of: phrase, options: [.caseInsensitive]) {
                action()
                text.removeSubrange(range)
            }
        }
        _ = lower

        text = transform(text, style: .tidyUp)
        if applyConcise {
            text = transform(text, style: .concise)
        }
        if applyProfessional {
            text = transform(text, style: .professional)
        } else if applyFriendly {
            text = transform(text, style: .friendly)
        } else if applyCasual {
            text = transform(text, style: .casual)
        }
        if applyAllCaps {
            text = text.uppercased()
        }
        if applyEmoji && !text.contains("😊") {
            text += " 😊"
        }
        return text
    }

    /// Rewrites spoken self-corrections such as "meet at 4, actually make it 5" -> "meet at 5"
    private static func resolveMidSentenceCorrections(_ input: String) -> String {
        var text = input
        // Pattern: "... <word/number> [,] actually make it <replacement>"
        let numOrWordCorrection = #"(?i)\b(\w+(?:\s+\w+)?)[,\s]+(?:actually\s+make\s+it|make\s+that|wait\s+no|i\s+mean)\s+(\w+(?:\s+\w+)?)"#
        if let regex = try? NSRegularExpression(pattern: numOrWordCorrection) {
            let range = NSRange(text.startIndex..., in: text)
            text = regex.stringByReplacingMatches(in: text, range: range, withTemplate: "$2")
        }
        return text
    }

    public static func transform(_ input: String, style: WritingToolStyle) -> String {
        var text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return "" }

        switch style {
        case .tidyUp:
            for pattern in fillerPatterns {
                text = regexReplace(text, pattern: pattern, replacement: "")
            }
            text = collapseDuplicateWords(text)
            text = normalizeSpacingAndCapitalization(text)
            return ensureTerminalPunctuation(text)

        case .proofread:
            for pattern in fillerPatterns {
                text = regexReplace(text, pattern: pattern, replacement: "")
            }
            text = collapseDuplicateWords(text)
            for (pattern, replacement) in quickFixes {
                text = regexReplace(text, pattern: pattern, replacement: replacement, caseInsensitive: true)
            }
            text = spellCheckEnglishWordsIfAvailable(text)
            text = normalizeSpacingAndCapitalization(text)
            return ensureTerminalPunctuation(text)

        case .friendly:
            var base = transform(text, style: .proofread)
            base = regexReplace(base, pattern: #"\bHello\b"#, replacement: "Hey", caseInsensitive: false)
            if base.hasSuffix(".") {
                base.removeLast()
                base += "!"
            }
            if !base.contains("😊") && !base.contains("✨") {
                base += " 😊"
            }
            return base

        case .casual:
            var base = transform(text, style: .proofread)
            let casualPairs: [(String, String)] = [
                (#"\bHello\b"#, "Hey"),
                (#"\bThank you\b"#, "Thanks"),
                (#"\bgoing to\b"#, "gonna"),
                (#"\bwant to\b"#, "wanna"),
                (#"\bPlease\b"#, "pls")
            ]
            for (pattern, rep) in casualPairs {
                base = regexReplace(base, pattern: pattern, replacement: rep, caseInsensitive: true)
            }
            return ensureTerminalPunctuation(normalizeSpacingAndCapitalization(base))

        case .professional:
            var base = transform(text, style: .proofread)
            let formalPairs: [(String, String)] = [
                (#"\bhey\b"#, "Hello"),
                (#"\bhi\b"#, "Hello"),
                (#"\byo\b"#, "Hello"),
                (#"\bthanks\b"#, "Thank you"),
                (#"\bthx\b"#, "Thank you"),
                (#"\bgonna\b"#, "going to"),
                (#"\bwanna\b"#, "want to"),
                (#"\bgotta\b"#, "have to"),
                (#"\bpls\b"#, "please"),
                (#"\bbro\b"#, "colleague"),
                (#"\bASAP\b"#, "as soon as possible")
            ]
            for (pattern, rep) in formalPairs {
                base = regexReplace(base, pattern: pattern, replacement: rep, caseInsensitive: true)
            }
            base = base.replacingOccurrences(of: "😊", with: "").replacingOccurrences(of: "!", with: ".")
            return ensureTerminalPunctuation(normalizeSpacingAndCapitalization(base))

        case .concise:
            var base = transform(text, style: .tidyUp)
            let fluff = [
                #"\bi just wanted to say that\b"#,
                #"\bi just wanted to\b"#,
                #"\bjust wanted to check in and\b"#,
                #"\bbasically\b[,\s]*"#,
                #"\bactually\b[,\s]*"#,
                #"\breally\b\s+"#,
                #"\bvery\b\s+"#,
                #"\bin order to\b"#,
                #"\bat this point in time\b"#,
                #"\bdue to the fact that\b"#
            ]
            for pattern in fluff {
                let rep: String
                if pattern.contains("order") { rep = "to" }
                else if pattern.contains("point") { rep = "now" }
                else if pattern.contains("fact") { rep = "because" }
                else { rep = "" }
                base = regexReplace(base, pattern: pattern, replacement: rep, caseInsensitive: true)
            }
            return ensureTerminalPunctuation(normalizeSpacingAndCapitalization(base))

        case .rephrase:
            var base = transform(text, style: .proofread)
            let flowReplacements: [(String, String)] = [
                (#"\bI think that\b"#, "In my view,"),
                (#"\bLet me know if you need anything\b"#, "Happy to help if you need anything else"),
                (#"\bCan you please\b"#, "Could you kindly")
            ]
            for (pat, rep) in flowReplacements {
                base = regexReplace(base, pattern: pat, replacement: rep, caseInsensitive: true)
            }
            return ensureTerminalPunctuation(normalizeSpacingAndCapitalization(base))
        }
    }

    /// Calls Google Gemini API if user provided an API key in Advanced Settings and backend is "cloud",
    /// automatically falling back to Android-parity local engine otherwise.
    public static func transformAsync(
        _ input: String,
        style: WritingToolStyle,
        customInstruction: String? = nil,
        apiKey: String = KeychainSharedBridge.loadGeminiApiKey(),
        backend: String = "cloud"
    ) async -> (text: String, usedCloudAI: Bool) {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return ("", false) }

        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard backend == "cloud", !key.isEmpty else {
            return (transform(trimmed, style: style), false)
        }

        let prompt = customInstruction?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
            ? "\(customInstruction!)\n\nInput text:\n\(trimmed)"
            : "\(style.geminiInstruction)\n\nInput text:\n\(trimmed)"

        if let cloudOutput = await callGeminiGenerateContent(prompt: prompt, apiKey: key) {
            return (cloudOutput, true)
        }
        return (transform(trimmed, style: style), false)
    }

    public static func processVoiceWithAI(
        _ transcript: String,
        existingContext: String = "",
        apiKey: String = KeychainSharedBridge.loadGeminiApiKey(),
        backend: String = "cloud"
    ) async -> (text: String, usedCloudAI: Bool) {
        let localCleaned = processVoiceTranscript(transcript)
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard backend == "cloud", !key.isEmpty, !transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return (localCleaned, false)
        }
        let prompt = """
        You are Gemini Rambler voice dictation cleaner.
        Clean up speech fillers (um, uh, ah), resolve mid-sentence self-corrections (e.g., "at 4, actually make it 5" -> "at 5"), fix punctuation and spelling, and execute any trailing style instruction (like "make it friendly" or "make it shorter"). Return ONLY the final text with no quotes or explanation.

        Context before cursor: \(existingContext)
        Spoken transcript: \(transcript)
        """
        if let cloudOutput = await callGeminiGenerateContent(prompt: prompt, apiKey: key) {
            return (cloudOutput, true)
        }
        return (localCleaned, false)
    }

    private static func callGeminiGenerateContent(prompt: String, apiKey: String) async -> String? {
        guard let encodedKey = apiKey.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=\(encodedKey)") else {
            return nil
        }
        let payload: [String: Any] = [
            "contents": [
                ["parts": [["text": prompt]]]
            ],
            "generationConfig": [
                "temperature": 0.25,
                "maxOutputTokens": 512
            ]
        ]
        guard let body = try? JSONSerialization.data(withJSONObject: payload) else { return nil }

        var req = URLRequest(url: url, timeoutInterval: 9.0)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = body

        do {
            let (data, response) = try await URLSession.shared.data(for: req)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode),
                  let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let candidates = json["candidates"] as? [[String: Any]],
                  let content = candidates.first?["content"] as? [String: Any],
                  let parts = content["parts"] as? [[String: Any]],
                  let text = parts.first?["text"] as? String else {
                return nil
            }
            let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
            return cleaned.isEmpty ? nil : cleaned
        } catch {
            return nil
        }
    }

    private static func spellCheckEnglishWordsIfAvailable(_ input: String) -> String {
        #if canImport(UIKit)
        // UITextChecker must run safely without requiring MainActor; skip on unit-test hosts lacking UI runtime if needed
        let checker = UITextChecker()
        var text = input
        var offset = 0
        while offset < (text as NSString).length {
            let misspelled = checker.rangeOfMisspelledWord(
                in: text,
                range: NSRange(location: 0, length: (text as NSString).length),
                startingAt: offset,
                wrap: false,
                language: "en_US"
            )
            if misspelled.location == NSNotFound { break }
            let word = (text as NSString).substring(with: misspelled)
            // Preserve acronyms / capitalized proper nouns
            if word == word.uppercased() || word.first?.isUppercase == true {
                offset = misspelled.location + misspelled.length
                continue
            }
            if let guesses = checker.guesses(forWordRange: misspelled, in: text, language: "en_US"),
               let best = guesses.first,
               !best.isEmpty {
                text = (text as NSString).replacingCharacters(in: misspelled, with: best)
                offset = misspelled.location + (best as NSString).length
            } else {
                offset = misspelled.location + misspelled.length
            }
        }
        return text
        #else
        return input
        #endif
    }

    private static func regexReplace(_ text: String, pattern: String, replacement: String, caseInsensitive: Bool = true) -> String {
        let options: NSRegularExpression.Options = caseInsensitive ? [.caseInsensitive] : []
        guard let regex = try? NSRegularExpression(pattern: pattern, options: options) else { return text }
        let range = NSRange(text.startIndex..., in: text)
        return regex.stringByReplacingMatches(in: text, options: [], range: range, withTemplate: replacement)
    }

    private static func collapseDuplicateWords(_ text: String) -> String {
        regexReplace(text, pattern: #"\b([A-Za-z]+)\s+\1\b"#, replacement: "$1", caseInsensitive: true)
    }

    private static func normalizeSpacingAndCapitalization(_ text: String) -> String {
        var cleaned = regexReplace(text, pattern: #"\s+"#, replacement: " ")
        cleaned = cleaned.replacingOccurrences(of: " ,", with: ",")
        cleaned = cleaned.replacingOccurrences(of: " .", with: ".")
        cleaned = cleaned.replacingOccurrences(of: " !", with: "!")
        cleaned = cleaned.replacingOccurrences(of: " ?", with: "?")
        cleaned = cleaned.trimmingCharacters(in: CharacterSet(charactersIn: " ,"))
        guard let first = cleaned.first else { return "" }
        return first.uppercased() + cleaned.dropFirst()
    }

    private static func ensureTerminalPunctuation(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let last = trimmed.last else { return "" }
        if [".", "!", "?", "😊", "✨"].contains(last) {
            return trimmed
        }
        return trimmed + "."
    }
}
