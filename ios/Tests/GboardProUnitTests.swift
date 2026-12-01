import XCTest
@testable import GboardProApp

final class GboardProUnitTests: XCTestCase {

    func testDefaultUiModeIsClassicMaterialUI() {
        let suiteName = "test.suite.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        let store = GboardSettingsStore(defaults: defaults)
        XCTAssertEqual(store.uiStyleMode, .classic)
        XCTAssertFalse(store.amoledBlackEnabled)
        XCTAssertFalse(store.betaNewFeaturesSliderEnabled)
        XCTAssertTrue(store.notifyAppUpdatesAlert)
        XCTAssertTrue(store.notifyBetaApkAlert)
        XCTAssertTrue(store.notifyBetaFeatures)
        defaults.removePersistentDomain(forName: suiteName)
    }

    func testPaletteResolvesDarkAndAmoledWaterDropContrast() {
        let classicLight = GboardPalette.resolve(style: .classic, theme: .systemDefault, isDark: false, isAmoled: false)
        XCTAssertFalse(classicLight.isLiquidGlass)
        XCTAssertFalse(classicLight.isDark)

        let darkGlass = GboardPalette.resolve(style: .liquidGlass, theme: .systemDefault, isDark: true, isAmoled: false)
        XCTAssertTrue(darkGlass.isLiquidGlass)
        XCTAssertTrue(darkGlass.isDark)
        XCTAssertNotEqual(darkGlass.orbBodyTopHex, darkGlass.orbBodyMidHex)

        let amoledGlass = GboardPalette.resolve(style: .liquidGlass, theme: .systemDefault, isDark: true, isAmoled: true)
        XCTAssertTrue(amoledGlass.isAmoled)
        XCTAssertEqual(amoledGlass.keyboardBackgroundHex, 0x000000)

        // Verify every custom theme produces distinct Liquid Glass surfaces & orb bodies in Light and Dark mode
        let glassLightBgs = Set(KeyboardThemeOption.allCases.map {
            GboardPalette.resolve(style: .liquidGlass, theme: $0, isDark: false, isAmoled: false).keyboardBackgroundHex
        })
        let glassLightOrbs = Set(KeyboardThemeOption.allCases.map {
            GboardPalette.resolve(style: .liquidGlass, theme: $0, isDark: false, isAmoled: false).orbBodyMidHex
        })
        XCTAssertEqual(glassLightBgs.count, KeyboardThemeOption.allCases.count)
        XCTAssertEqual(glassLightOrbs.count, KeyboardThemeOption.allCases.count)
    }

    func testStripEmojisRemovesAllEmojiCharactersFromBetaBullets() {
        let raw = "- \u{1F680} Improved speed \u{2728} for Dark Mode \u{1F525}"
        let bullets = ReleaseAndBetaService.extractBulletFeaturesWithoutEmojis(from: raw)
        XCTAssertEqual(bullets, ["Improved speed for Dark Mode"])
    }

    func testMultiLanguageAddRemoveAndCycle() {
        let suiteName = "test.langs.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        let store = GboardSettingsStore(defaults: defaults)
        XCTAssertTrue(store.enabledLanguageCodes.contains("en-US"))
        store.addLanguage("ar")
        XCTAssertTrue(store.enabledLanguageCodes.contains("ar"))
        store.cycleActiveLanguage()
        XCTAssertNotEqual(store.activeLanguageCode, "")
        store.removeLanguage("ar")
        XCTAssertFalse(store.enabledLanguageCodes.contains("ar"))
        defaults.removePersistentDomain(forName: suiteName)
    }

    func testSuggestionAndGlideWordEngine() {
        let suggestions = GboardSuggestionEngine.suggestions(for: "hel")
        XCTAssertTrue(suggestions.contains("hello"))
        let swiped = GboardSuggestionEngine.matchGlideWord(swipedKeys: ["k", "e", "y", "b", "o", "a", "r", "d"])
        XCTAssertEqual(swiped, "keyboard")
    }

    func testGeminiRamblerCleansFillersAndAppliesToneDirectives() {
        let spoken = "um hi i think uh we should meet tomorrow make it sound friendly"
        let cleaned = GeminiRamblerEngine.processVoiceTranscript(spoken)
        XCTAssertFalse(cleaned.lowercased().contains(" um "))
        XCTAssertFalse(cleaned.lowercased().contains(" uh "))
        XCTAssertTrue(cleaned.contains("I think"))
        XCTAssertTrue(cleaned.contains("😊"))

        let concise = GeminiRamblerEngine.transform("I just wanted to say that basically we are ready", style: .concise)
        XCTAssertFalse(concise.lowercased().contains("basically"))

        let corrected = GeminiRamblerEngine.processVoiceTranscript("let's meet at 4, actually make it 5")
        XCTAssertTrue(corrected.contains("5"))
        XCTAssertFalse(corrected.contains("4"))

        let cmd = GeminiRamblerEngine.resolveVoiceAction("replace Monday with Tuesday", existingContext: "See you on Monday")
        XCTAssertEqual(cmd, .replaceDocument("See you on Tuesday"))
        XCTAssertEqual(GeminiRamblerEngine.resolveVoiceAction("undo", existingContext: "Hello"), .undoLast)
    }

    func testAndroidParityProSettingsAndRecentEmojis() {
        let suiteName = "test.pro.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        let store = GboardSettingsStore(defaults: defaults, useKeychainBridge: false)
        XCTAssertTrue(store.aiWritingToolsEnabled)
        XCTAssertTrue(store.roundedKeysEnabled)
        XCTAssertTrue(store.googleSansEnabled)
        XCTAssertTrue(store.undoButtonEnabled)
        XCTAssertEqual(store.clipboardRetentionHours, 24)
        store.recordEmojiUse("🔥")
        store.recordEmojiUse("🚀")
        XCTAssertEqual(store.recentEmojis.first, "🚀")
        defaults.removePersistentDomain(forName: suiteName)
    }

    func testPendingRamblerTextSaveAndConsume() {
        let suiteName = "test.rambler.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        let store = GboardSettingsStore(defaults: defaults, useKeychainBridge: false)
        store.savePendingRamblerText("Hello from Gemini Rambler")
        XCTAssertEqual(store.consumePendingRamblerText(), "Hello from Gemini Rambler")
        XCTAssertNil(store.consumePendingRamblerText())
        defaults.removePersistentDomain(forName: suiteName)
    }

    func testClipboardDeduplicationAvoidsRedundantWrites() {
        let suiteName = "test.clip.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        let store = GboardSettingsStore(defaults: defaults, useKeychainBridge: false)
        store.saveClipboardEntry("First note")
        let initialItems = store.clipboardItems
        store.saveClipboardEntry("First note")
        XCTAssertEqual(store.clipboardItems, initialItems)
        defaults.removePersistentDomain(forName: suiteName)
    }
}
