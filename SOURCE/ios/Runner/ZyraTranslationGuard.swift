// LOCK54 / Q272 / AP-015. Native initiation fence; no automatic model fetch.
import Flutter
import UIKit
import Network
import MLKitTranslate
import MLKitCommon

protocol ZyraTranslationEngine {
  func ready(_ language: String) -> Bool
  func downloaded() -> [String]
  func translate(_ text: String, source: String, target: String,
                 completion: @escaping (String?) -> Void)
  func prepare(_ language: String, completion: @escaping (Bool) -> Void) -> () -> Void
  func remove(_ language: String, completion: @escaping (Bool) -> Void)
}

enum ZyraTranslationPath { case unknown, offline, constrained, ready }

// All calls and completions enter the main queue. busy remains held across
// asynchronous SDK work; delete/check/translation cannot race owned downloads.
// A cancelled download keeps the queue quarantined until its terminal callback.
final class ZyraTranslationCoordinator {
  static let languages: Set<String> = [
    "en", "ar", "ur", "fa", "tr", "id", "ms", "bn", "hi", "fr", "de",
    "es", "nl", "it", "ru", "sw", "sq"
  ]
  private let engine: ZyraTranslationEngine
  private let path: () -> ZyraTranslationPath
  private let foreground: () -> Bool
  private struct Operation {
    let run: (@escaping () -> Void) -> Void
    let reject: (String) -> Void
  }
  private var pending: [Operation] = []
  private var busy = false
  private var cancelDownload: (() -> Void)?
  private var blockedDownload: ((String) -> Void)?
  private var quarantineReason: String?

  init(engine: ZyraTranslationEngine, path: @escaping () -> ZyraTranslationPath,
       foreground: @escaping () -> Bool) {
    self.engine = engine; self.path = path; self.foreground = foreground
  }

  func pathOrActivityChanged() {
    dispatchPrecondition(condition: .onQueue(.main))
    if !foreground() || path() != .ready { stopDownload(denial() ?? "download_stopped") }
  }

  private func stopDownload(_ reason: String) {
    guard blockedDownload != nil, quarantineReason == nil else { return }
    quarantineReason = reason
    let abandoned = pending; pending.removeAll()
    blockedDownload?(reason)
    abandoned.forEach { $0.reject(reason) }
    cancelDownload?()
  }
  private func drain() {
    guard !busy, !pending.isEmpty else { return }
    busy = true
    let action = pending.removeFirst()
    var finished = false
    action.run { [weak self] in
      guard !finished else { return }; finished = true
      self?.busy = false; self?.drain()
    }
  }
  private func denial() -> String? {
    guard foreground() else { return "unavailable" }
    switch path() {
    case .ready: return nil
    case .constrained: return "wifi_required"
    case .offline: return "offline"
    case .unknown: return "network_unknown"
    }
  }

  func handle(_ method: String, arguments: [String: Any], result: @escaping FlutterResult) {
    dispatchPrecondition(condition: .onQueue(.main))
    if let reason = quarantineReason {
      result(FlutterError(code: reason, message: nil, details: nil)); return
    }
    pending.append(Operation(run: { [self] finish in
      var replied = false
      func reply(_ value: Any?) {
        guard !replied else { return }; replied = true; result(value)
      }
      func fail(_ code: String) { reply(FlutterError(code: code, message: nil, details: nil)) }
      switch method {
      case "downloaded":
        reply(engine.downloaded().filter(Self.languages.contains).sorted()); finish()
      case "translate":
        guard let source = arguments["source"] as? String,
              let target = arguments["target"] as? String,
              let text = arguments["text"] as? String,
              Self.languages.contains(source), Self.languages.contains(target),
              source != target, !text.isEmpty, foreground() else {
          fail("unavailable"); finish(); return
        }
        // Direct translation never calls downloadModelIfNeeded, even if the
        // cache disappears between this check and the SDK call. SDK returns an error.
        guard engine.ready(source), engine.ready(target) else {
          fail("model_not_ready"); finish(); return
        }
        engine.translate(text, source: source, target: target) { translated in
          DispatchQueue.main.async {
            if self.engine.ready(source), self.engine.ready(target),
               let translated, !translated.isEmpty, self.foreground() {
              reply(translated)
            } else { fail("translation_failed") }
            finish()
          }
        }
      case "prepare":
        guard let language = arguments["language"] as? String,
              Self.languages.contains(language), arguments["userInitiated"] as? Bool == true else {
          fail("unavailable"); finish(); return
        }
        if engine.ready(language) { reply(true); finish(); return }
        // No await, callback or scheduling gap between this actual path check
        // and initiation. Unknown paths never authorize fetching.
        if let reason = denial() { fail(reason); finish(); return }
        var tokenActive = true
        self.blockedDownload = { reason in fail(reason) }
        let cancel = engine.prepare(language) { success in
          DispatchQueue.main.async {
            guard tokenActive else { return }; tokenActive = false
            self.cancelDownload = nil; self.blockedDownload = nil
            self.quarantineReason = nil
            if success && self.engine.ready(language) && self.denial() == nil { reply(true) }
            else { fail(self.denial() ?? "download_stopped") }
            finish()
          }
        }
        self.cancelDownload = cancel
        // Fail closed if the SDK never sends a terminal notification. Do not
        // release the serialization fence merely because cancellation was requested.
        DispatchQueue.main.asyncAfter(deadline: .now() + 180) {
          if tokenActive { self.stopDownload("download_stopped") }
        }
      case "remove":
        guard let language = arguments["language"] as? String,
              Self.languages.contains(language), language != "en", foreground() else {
          fail("unavailable"); finish(); return
        }
        engine.remove(language) { success in
          DispatchQueue.main.async {
            reply(success && !self.engine.ready(language)); finish()
          }
        }
      default: reply(FlutterMethodNotImplemented); finish()
      }
    }, reject: { reason in result(FlutterError(code: reason, message: nil, details: nil)) }))
    drain()
  }
}

private final class ZyraMLKitTranslationEngine: ZyraTranslationEngine {
  private let manager = ModelManager.modelManager()
  private func model(_ code: String) -> TranslateRemoteModel {
    TranslateRemoteModel.translateRemoteModel(language: TranslateLanguage(rawValue: code))
  }
  // Exact MLKTranslateRemoteModel.h: English is built in. Never construct,
  // download or delete a TranslateRemoteModel for English.
  func ready(_ language: String) -> Bool { language == "en" || manager.isModelDownloaded(model(language)) }
  func downloaded() -> [String] { manager.downloadedTranslateModels.map { $0.language.rawValue }.filter { $0 != "en" } }
  func translate(_ text: String, source: String, target: String,
                 completion: @escaping (String?) -> Void) {
    let translator = Translator.translator(options: TranslatorOptions(
      sourceLanguage: TranslateLanguage(rawValue: source), targetLanguage: TranslateLanguage(rawValue: target)))
    translator.translate(text) { value, error in
      _ = translator // retain only until completion; never retain member text/results
      completion(error == nil ? value : nil)
    }
  }
  func remove(_ language: String, completion: @escaping (Bool) -> Void) {
    manager.deleteDownloadedModel(model(language)) { error in completion(error == nil) }
  }
  func prepare(_ language: String, completion: @escaping (Bool) -> Void) -> () -> Void {
    let model = model(language)
    var tokens: [NSObjectProtocol] = []
    var settled = false
    func complete(_ success: Bool) {
      guard !settled else { return }; settled = true
      tokens.forEach(NotificationCenter.default.removeObserver); tokens.removeAll()
      completion(success)
    }
    for (name, success) in [(Notification.Name.mlkitModelDownloadDidSucceed, true),
                            (Notification.Name.mlkitModelDownloadDidFail, false)] {
      tokens.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { note in
        guard let subject = note.userInfo?[ModelDownloadUserInfoKey.remoteModel.rawValue] as? RemoteModel,
              subject == model else { return }
        complete(success)
      })
    }
    let progress = manager.download(model, conditions: ModelDownloadConditions(
      allowsCellularAccess: true, allowsBackgroundDownloading: false))
    return { if !settled { progress.cancel() } }
  }
}

// A shared coordinator fences work across all Flutter engines. Stock fetch
// methods are replaced after generated registration on every engine.
final class ZyraTranslationGuard {
  private static let monitor = NWPathMonitor()
  private static var observedPath = false
  private static var active = false
  private static var started = false
  private static var observers: [NSObjectProtocol] = []
  private static let coordinator = ZyraTranslationCoordinator(
    engine: ZyraMLKitTranslationEngine(),
    path: {
      guard observedPath else { return .unknown }
      let path = monitor.currentPath
      guard path.status == .satisfied else { return .offline }
      return path.isConstrained ? .constrained : .ready
    }, foreground: { active })
  private let channel: FlutterMethodChannel
  private let stockFence: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    if !Self.started {
      Self.started = true; Self.active = UIApplication.shared.applicationState == .active
      Self.monitor.pathUpdateHandler = { _ in
        Self.observedPath = true; Self.coordinator.pathOrActivityChanged()
      }
      Self.monitor.start(queue: .main)
      for (name, active) in [(UIApplication.didBecomeActiveNotification, true),
                              (UIApplication.willResignActiveNotification, false)] {
        Self.observers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { _ in
          Self.active = active; Self.coordinator.pathOrActivityChanged()
        })
      }
    }
    stockFence = FlutterMethodChannel(name: "google_mlkit_on_device_translator", binaryMessenger: messenger)
    stockFence.setMethodCallHandler { _, result in
      result(FlutterError(code: "guarded_translation_required", message: nil, details: nil))
    }
    channel = FlutterMethodChannel(name: "app.zyraconnect.zyra/translation", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      Self.coordinator.handle(call.method, arguments: call.arguments as? [String: Any] ?? [:], result: result)
    }
  }
}
