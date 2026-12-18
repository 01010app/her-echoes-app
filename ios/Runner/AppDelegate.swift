import UIKit
import Flutter
import StoreKit
import flutter_local_notifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { (registry) in
      GeneratedPluginRegistrant.register(with: registry)
    }
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    }
    GeneratedPluginRegistrant.register(with: self)
    if let registrar = self.registrar(forPlugin: "HerEchoesStoreKitPlugin") {
      HerEchoesStoreKitPlugin.register(with: registrar)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

/// Canal "herechoes/storekit": suscripciones activas según StoreKit 2.
/// Lo usa lib/core/subscription_provider.dart (reemplazo de RevenueCat).
class HerEchoesStoreKitPlugin: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "herechoes/storekit",
      binaryMessenger: registrar.messenger()
    )
    registrar.addMethodCallDelegate(HerEchoesStoreKitPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "activeProductIds":
      Task {
        let ids = await HerEchoesStoreKitPlugin.activeProductIds()
        DispatchQueue.main.async { result(ids) }
      }
    case "sync":
      // "Restaurar compras": sincroniza con el App Store (puede pedir sesión).
      Task {
        do {
          try await AppStore.sync()
        } catch {
          // El usuario canceló o no hay conexión: se informa lo que haya.
        }
        let ids = await HerEchoesStoreKitPlugin.activeProductIds()
        DispatchQueue.main.async { result(ids) }
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// Productos con derecho vigente: transacciones verificadas por StoreKit,
  /// no reembolsadas y no vencidas. Incluye las compartidas en familia.
  static func activeProductIds() async -> [String] {
    var ids: [String] = []
    for await entitlement in Transaction.currentEntitlements {
      guard case .verified(let transaction) = entitlement else { continue }
      if transaction.revocationDate != nil { continue }
      if let expiration = transaction.expirationDate, expiration < Date() { continue }
      ids.append(transaction.productID)
    }
    return ids
  }
}
