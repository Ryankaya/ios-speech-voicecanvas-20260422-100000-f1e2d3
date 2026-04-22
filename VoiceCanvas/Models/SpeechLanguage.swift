import Foundation

struct SpeechLanguage: Identifiable, Hashable {
    let id: String
    let locale: Locale
    let displayName: String

    static let supported: [SpeechLanguage] = [
        SpeechLanguage(id: "en-US", locale: Locale(identifier: "en-US"), displayName: "English (US)"),
        SpeechLanguage(id: "en-GB", locale: Locale(identifier: "en-GB"), displayName: "English (UK)"),
        SpeechLanguage(id: "es-ES", locale: Locale(identifier: "es-ES"), displayName: "Spanish"),
        SpeechLanguage(id: "fr-FR", locale: Locale(identifier: "fr-FR"), displayName: "French"),
        SpeechLanguage(id: "de-DE", locale: Locale(identifier: "de-DE"), displayName: "German"),
        SpeechLanguage(id: "it-IT", locale: Locale(identifier: "it-IT"), displayName: "Italian"),
        SpeechLanguage(id: "ja-JP", locale: Locale(identifier: "ja-JP"), displayName: "Japanese"),
        SpeechLanguage(id: "zh-Hans", locale: Locale(identifier: "zh-Hans"), displayName: "Chinese (Simplified)"),
        SpeechLanguage(id: "pt-BR", locale: Locale(identifier: "pt-BR"), displayName: "Portuguese (Brazil)"),
        SpeechLanguage(id: "ko-KR", locale: Locale(identifier: "ko-KR"), displayName: "Korean"),
        SpeechLanguage(id: "tr-TR", locale: Locale(identifier: "tr-TR"), displayName: "Turkish"),
        SpeechLanguage(id: "ar-SA", locale: Locale(identifier: "ar-SA"), displayName: "Arabic"),
    ]

    static let `default` = supported[0]
}
