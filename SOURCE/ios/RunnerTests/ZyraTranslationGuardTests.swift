// Native fixture tests for the Q273-approved route when available.
// These are not executed by Dart tests and never instantiate the ML Kit engine.
import XCTest
import Flutter
@testable import Runner

private final class TranslationEngineFixture: ZyraTranslationEngine {
  var models: Set<String> = ["en"]
  var calls: [String] = []
  var translation: ((String?) -> Void)?
  var preparation: ((Bool) -> Void)?
  var removals: [(String, (Bool) -> Void)] = []
  var cancellations = 0
  func ready(_ language: String) -> Bool { models.contains(language) }
  func downloaded() -> [String] { Array(models.subtracting(["en"])) }
  func translate(_ text: String, source: String, target: String, completion: @escaping (String?) -> Void) {
    calls.append("translate"); translation = completion
  }
  func prepare(_ language: String, completion: @escaping (Bool) -> Void) -> () -> Void {
    calls.append("prepare:" + language); preparation = completion
    return { self.cancellations += 1 }
  }
  func remove(_ language: String, completion: @escaping (Bool) -> Void) {
    calls.append("remove:" + language); removals.append((language, completion))
  }
}

@MainActor
final class ZyraTranslationGuardTests: XCTestCase {
  func testUnknownOfflineAndLowDataNeverInitiateFetch() {
    for (path, code) in [(ZyraTranslationPath.unknown, "network_unknown"),
                         (.offline, "offline"), (.constrained, "wifi_required")] {
      let engine = TranslationEngineFixture()
      let gate = ZyraTranslationCoordinator(engine: engine, path: { path }, foreground: { true })
      var replies: [Any?] = []
      gate.handle("prepare", arguments: ["language": "ar", "userInitiated": true]) { replies.append($0) }
      XCTAssertEqual(engine.calls.count, 0)
      XCTAssertEqual(replies.compactMap { $0 as? FlutterError }.first?.code, code)
    }
  }
  func testPreparationRequiresTapAuthorityAndEnglishIsNeverRemoved() {
    let engine = TranslationEngineFixture()
    let gate = ZyraTranslationCoordinator(engine: engine, path: { .ready }, foreground: { true })
    gate.handle("prepare", arguments: ["language": "ar"]) { XCTAssertTrue($0 is FlutterError) }
    gate.handle("remove", arguments: ["language": "en"]) { XCTAssertTrue($0 is FlutterError) }
    gate.handle("prepare", arguments: ["language": "en", "userInitiated": true]) { XCTAssertEqual($0 as? Bool, true) }
    XCTAssertTrue(engine.calls.isEmpty)
  }
  func testCachedOfflineTranslationDoesNotPrepareOrFetch() async {
    let engine = TranslationEngineFixture(); engine.models.insert("ar")
    let gate = ZyraTranslationCoordinator(engine: engine, path: { .offline }, foreground: { true })
    let done = expectation(description: "cached result")
    gate.handle("translate", arguments: ["source": "ar", "target": "en", "text": "fixture"]) {
      XCTAssertEqual($0 as? String, "fixture result"); done.fulfill()
    }
    engine.translation?("fixture result")
    await fulfillment(of: [done], timeout: 1)
    XCTAssertEqual(engine.calls, ["translate"])
  }
  func testMissingSourceOrTargetNeverTriggersImplicitPreparation() {
    for (source, target) in [("ar", "en"), ("en", "ar"), ("ar", "ur")] {
      let engine = TranslationEngineFixture()
      let gate = ZyraTranslationCoordinator(engine: engine, path: { .ready }, foreground: { true })
      gate.handle("translate", arguments: ["source": source, "target": target, "text": "fixture"]) {
        XCTAssertEqual(($0 as? FlutterError)?.code, "model_not_ready")
      }
      XCTAssertTrue(engine.calls.isEmpty)
    }
  }
  func testCacheDisappearanceFailsWithoutRefetchAndDuplicateReplies() async {
    let engine = TranslationEngineFixture(); engine.models.insert("ar")
    let gate = ZyraTranslationCoordinator(engine: engine, path: { .ready }, foreground: { true })
    let done = expectation(description: "cache removed"); done.assertForOverFulfill = true
    var replies = 0
    gate.handle("translate", arguments: ["source": "ar", "target": "en", "text": "fixture"]) {
      replies += 1; XCTAssertEqual(($0 as? FlutterError)?.code, "translation_failed"); done.fulfill()
    }
    engine.models.remove("ar"); engine.translation?("stale result"); engine.translation?("duplicate")
    await fulfillment(of: [done], timeout: 1)
    XCTAssertEqual(replies, 1); XCTAssertEqual(engine.calls, ["translate"])
  }
  func testAsyncTranslationHoldsRemovalUntilItsCompletion() async {
    let engine = TranslationEngineFixture(); engine.models.insert("ar")
    let gate = ZyraTranslationCoordinator(engine: engine, path: { .ready }, foreground: { true })
    let translated = expectation(description: "translation")
    gate.handle("translate", arguments: ["source": "ar", "target": "en", "text": "fixture"]) { _ in translated.fulfill() }
    gate.handle("remove", arguments: ["language": "ar"]) { _ in }
    XCTAssertEqual(engine.calls, ["translate"])
    engine.translation?("fixture result"); await fulfillment(of: [translated], timeout: 1)
    XCTAssertEqual(engine.calls, ["translate", "remove:ar"])
    engine.models.remove("ar"); engine.removals.first?.1(true)
  }
  func testPathChangeCancelsOwnedFetchButKeepsFenceUntilTerminalCallback() async {
    let engine = TranslationEngineFixture(); var path = ZyraTranslationPath.ready
    let gate = ZyraTranslationCoordinator(engine: engine, path: { path }, foreground: { true })
    var replies = 0
    gate.handle("prepare", arguments: ["language": "ar", "userInitiated": true]) {
      replies += 1; XCTAssertEqual(($0 as? FlutterError)?.code, "wifi_required")
    }
    gate.handle("remove", arguments: ["language": "ur"]) { _ in }
    path = .constrained; gate.pathOrActivityChanged()
    XCTAssertEqual(engine.cancellations, 1); XCTAssertEqual(replies, 1)
    XCTAssertEqual(engine.calls, ["prepare:ar"])
    engine.preparation?(false); engine.preparation?(false)
    let drained = expectation(description: "terminal callback drained")
    DispatchQueue.main.async { drained.fulfill() }
    await fulfillment(of: [drained], timeout: 1)
    XCTAssertEqual(replies, 1); XCTAssertEqual(engine.calls, ["prepare:ar"])
    gate.handle("remove", arguments: ["language": "ur"]) { _ in }
    XCTAssertEqual(engine.calls, ["prepare:ar", "remove:ur"])
  }
  func testQuarantineRejectsQueuedAndNewWorkWithoutTerminalNotification() async {
    let engine = TranslationEngineFixture(); var path = ZyraTranslationPath.ready
    let gate = ZyraTranslationCoordinator(engine: engine, path: { path }, foreground: { true })
    var codes: [String] = []
    let reply: FlutterResult = { codes.append(($0 as? FlutterError)?.code ?? "unexpected") }
    gate.handle("prepare", arguments: ["language": "ar", "userInitiated": true], result: reply)
    gate.handle("translate", arguments: ["source": "ar", "target": "en", "text": "fixture"], result: reply)
    gate.handle("remove", arguments: ["language": "ur"], result: reply)
    path = .constrained; gate.pathOrActivityChanged(); gate.pathOrActivityChanged()
    XCTAssertEqual(codes, Array(repeating: "wifi_required", count: 3))
    XCTAssertEqual(engine.cancellations, 1)
    gate.handle("translate", arguments: ["source": "ar", "target": "en", "text": "new fixture"], result: reply)
    gate.handle("downloaded", arguments: [:], result: reply)
    XCTAssertEqual(codes, Array(repeating: "wifi_required", count: 5))
    XCTAssertEqual(engine.calls, ["prepare:ar"])
    engine.preparation?(false)
    let drained = expectation(description: "terminal callback releases quarantine")
    DispatchQueue.main.async { drained.fulfill() }
    await fulfillment(of: [drained], timeout: 1)
    gate.handle("downloaded", arguments: [:]) { XCTAssertNotNil($0 as? [String]) }
    XCTAssertEqual(engine.calls, ["prepare:ar"])
  }
  func testBackgroundAndUnsupportedLanguagesNeverInitiateFetch() {
    let engine = TranslationEngineFixture()
    let gate = ZyraTranslationCoordinator(engine: engine, path: { .ready }, foreground: { false })
    for code in ["ar", "ps", "und"] {
      gate.handle("prepare", arguments: ["language": code, "userInitiated": true]) { XCTAssertTrue($0 is FlutterError) }
    }
    XCTAssertTrue(engine.calls.isEmpty)
  }
}
