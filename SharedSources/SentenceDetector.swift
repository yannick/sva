import Foundation

/// Detects complete sentences in streaming text
public class SentenceDetector {
    private var buffer: String = ""
    private let sentenceEndings: Set<Character> = [".", "!", "?"]
    private let minSentenceLength = 10

    public init() {}

    /// Add new text to the buffer and return any completed sentences
    public func addText(_ text: String) -> [String] {
        buffer += text
        return extractCompleteSentences()
    }

    /// Extract and return complete sentences from the buffer
    private func extractCompleteSentences() -> [String] {
        var sentences: [String] = []

        while true {
            guard let sentence = findNextSentence() else {
                break
            }
            sentences.append(sentence)
        }

        return sentences
    }

    /// Find the next complete sentence in the buffer
    private func findNextSentence() -> String? {
        // Look for sentence endings
        for (index, char) in buffer.enumerated() {
            if sentenceEndings.contains(char) {
                // Check if there's a space or end of string after the punctuation
                let nextIndex = buffer.index(buffer.startIndex, offsetBy: index + 1)

                if nextIndex >= buffer.endIndex || buffer[nextIndex].isWhitespace {
                    // Found a complete sentence
                    let endIndex = buffer.index(buffer.startIndex, offsetBy: index + 1)
                    let sentence = String(buffer[..<endIndex]).trimmingCharacters(in: .whitespacesAndNewlines)

                    // Only return if it meets minimum length requirement
                    if sentence.count >= minSentenceLength {
                        // Remove the sentence from buffer
                        buffer.removeSubrange(..<endIndex)
                        buffer = buffer.trimmingCharacters(in: .whitespacesAndNewlines)
                        return sentence
                    }
                }
            }
        }

        return nil
    }

    /// Get any remaining text in the buffer (for end of transcription)
    public func flush() -> String? {
        let remaining = buffer.trimmingCharacters(in: .whitespacesAndNewlines)
        buffer = ""
        return remaining.isEmpty ? nil : remaining
    }

    /// Reset the detector
    public func reset() {
        buffer = ""
    }
}
