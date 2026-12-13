import Foundation
import UIKit
import WebKit
import Capacitor

/// PrePlanBridgePlugin — iOS counterpart of the Android shell's native surface
/// for Pre-Incident Planner: `BillingBridge` (Play Billing) + `AndroidBridge`
/// (saveTextFile / saveBlob / setSubScreen — exactly the Android Bridge class's
/// three methods; the core calls no other native surface: no camera, no
/// photos, no geolocation, no external links, no network). A document-start
/// user script defines both objects with the exact JS-facing names/signatures
/// the shipped web core calls; StoreKit 2 (product preplan_pro_unlock, $0.99
/// non-consumable) backs billing, and state is pushed through
/// `window.__onBilling` as a JSON string in the Android shape:
///   {"owned": <bool>, "status": ..., "price": "...", "debug": "..."}
/// Argument-order notes (mirroring the shipped core's actual calls):
/// the page calls `AndroidBridge.saveTextFile(payload, 'preplan-backup.json')`
/// — content first, filename second — and
/// `AndroidBridge.saveBlob(b64, 'application/pdf', fname)` — three arguments
/// (base64, MIME type, filename); the blob-download shim calls saveBlob with
/// two arguments (base64, download filename). The shim below honors all
/// three call shapes exactly as the page makes them.
/// Blob-anchor downloads (the core's PDF/backup fallback path) are
/// intercepted exactly like the Android shell's BLOB_SHIM and routed to the
/// share sheet via saveBlob. Safe-area insets are pushed through
/// `window.__setInsets`, mirroring the Android shell's CSS-var transport.
/// Backup restore uses the page's own <input type="file" accept=".json">,
/// which WKWebView serves with the system document picker — no native
/// surface is needed for it.
/// The core's promo-code entry is cut from the iOS copy (Jim's 2026-12-02
/// ruling: promo-code entry never ships on iOS), so the promo grant path
/// has no writer on this platform.
@objc(PrePlanBridgePlugin)
public class PrePlanBridgePlugin: CAPPlugin, CAPBridgedPlugin {

    public let identifier = "PrePlanBridgePlugin"
    public let jsName = "PrePlanBridge"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "billingBuy", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "billingRestore", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "billingRefresh", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "saveTextFile", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "saveBlob", returnType: CAPPluginReturnPromise)
    ]

    private static let shimJS = #"""
(function(){
  if (window.BillingBridge) return;
  function plugin(){ return window.Capacitor && window.Capacitor.Plugins && window.Capacitor.Plugins.PrePlanBridge; }
  function callNative(name, opts){ var p = plugin(); if (p && p[name]) { try { var r = p[name](opts || {}); if (r && r.catch) r.catch(function(){}); } catch(e){} } }
  window.__ppBillingState = '';
  window.BillingBridge = {
    getState: function(){ callNative('billingRefresh', {}); return window.__ppBillingState || ''; },
    refresh: function(){ callNative('billingRefresh', {}); },
    buy: function(){ callNative('billingBuy', {}); },
    restore: function(){ callNative('billingRestore', {}); }
  };
  window.AndroidBridge = {
    saveTextFile: function(content, name){ callNative('saveTextFile', {name: name || 'preplan-backup.json', content: content || ''}); },
    saveBlob: function(b64, a, b){
      var name = b || (a && a.indexOf('/') === -1 ? a : 'preplan-export.pdf');
      callNative('saveBlob', {base64: b64 || '', name: name || 'preplan-export.pdf'});
    },
    setSubScreen: function(sub){ window.__ppSubScreen = sub; }
  };
  // Blob-download shim — mirrors the Android shell's BLOB_SHIM exactly:
  // intercept <a download> clicks on blob: URLs and hand the bytes to native.
  function blobToB64(blob, cb){ var r = new FileReader(); r.onload = function(){ cb((r.result || '').split(',')[1] || ''); }; r.readAsDataURL(blob); }
  document.addEventListener('click', function(e){
    var a = e.target && e.target.closest ? e.target.closest('a[download]') : null;
    if (!a) return;
    var href = a.getAttribute('href') || '';
    if (href.indexOf('blob:') === 0) {
      e.preventDefault();
      fetch(href).then(function(r){ return r.blob(); }).then(function(b){
        blobToB64(b, function(b64){ try { window.AndroidBridge.saveBlob(b64, a.getAttribute('download') || 'export.txt'); } catch(x){} });
      }).catch(function(){});
    }
  }, true);
  // Safe-area insets -> the page's __setInsets transport (Android parity).
  function probeInsets(){ try {
    var d = document.createElement('div');
    d.style.cssText = 'position:fixed;top:0;left:0;width:0;visibility:hidden;padding-top:env(safe-area-inset-top,0px);padding-bottom:env(safe-area-inset-bottom,0px)';
    (document.documentElement || document.body).appendChild(d);
    var cs = getComputedStyle(d);
    var t = parseFloat(cs.paddingTop) || 0, b = parseFloat(cs.paddingBottom) || 0;
    d.remove();
    if (window.__setInsets) window.__setInsets(Math.round(t), Math.round(b));
  } catch(e){} }
  document.addEventListener('DOMContentLoaded', function(){ probeInsets(); setTimeout(probeInsets, 600); });
  window.addEventListener('resize', probeInsets);
})();
"""#

    private let store = StoreKitManager()

    override public func load() {
        if let webView = bridge?.webView {
            webView.configuration.userContentController.addUserScript(
                WKUserScript(source: PrePlanBridgePlugin.shimJS, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        }
        store.onState = { [weak self] json in self?.pushBilling(json) }
        store.onToast = { [weak self] msg in self?.toast(msg) }
        store.refresh()
        NotificationCenter.default.addObserver(self, selector: #selector(appDidBecomeActive),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
        for delay in [2.0, 5.0] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                guard let self else { return }
                self.pushBilling(self.store.stateJSON())
            }
        }
    }

    @objc private func appDidBecomeActive() {
        store.refresh()
        eval("window.__onNativeResume&&window.__onNativeResume()")
    }

    private func eval(_ js: String) {
        DispatchQueue.main.async { [weak self] in
            self?.bridge?.webView?.evaluateJavaScript(js, completionHandler: nil)
        }
    }

    private func jsStringLiteral(_ s: String) -> String {
        guard let data = try? JSONSerialization.data(withJSONObject: [s]),
              let arr = String(data: data, encoding: .utf8),
              arr.count >= 2 else { return "\"\"" }
        return String(arr.dropFirst().dropLast())
    }

    private func pushBilling(_ json: String) {
        eval("window.__ppBillingState=\(jsStringLiteral(json));window.__onBilling&&window.__onBilling(\(jsStringLiteral(json)))")
    }

    private func toast(_ msg: String) {
        eval("window.toast&&window.toast(\(jsStringLiteral(msg)))")
    }

    @objc func billingBuy(_ call: CAPPluginCall) { store.buy(); call.resolve() }
    @objc func billingRestore(_ call: CAPPluginCall) { store.restore(); call.resolve() }
    @objc func billingRefresh(_ call: CAPPluginCall) { store.refresh(); call.resolve() }

    private func presentShare(items: [Any], _ call: CAPPluginCall) {
        DispatchQueue.main.async { [weak self] in
            guard let vc = self?.bridge?.viewController else { call.resolve(); return }
            let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
            if let pop = activity.popoverPresentationController {
                pop.sourceView = vc.view
                pop.sourceRect = CGRect(x: vc.view.bounds.midX, y: vc.view.bounds.midY, width: 0, height: 0)
            }
            vc.present(activity, animated: true, completion: nil)
            call.resolve()
        }
    }

    @objc func saveTextFile(_ call: CAPPluginCall) {
        let name = call.getString("name") ?? "export.txt"
        let content = call.getString("content") ?? ""
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try content.write(to: url, atomically: true, encoding: .utf8)
            presentShare(items: [url], call)
        } catch {
            presentShare(items: [content], call)
        }
    }

    @objc func saveBlob(_ call: CAPPluginCall) {
        let name = call.getString("name") ?? "export.txt"
        let base64 = call.getString("base64") ?? ""
        guard let data = Data(base64Encoded: base64) else {
            presentShare(items: [base64], call)
            return
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try data.write(to: url, options: .atomic)
            presentShare(items: [url], call)
        } catch {
            call.resolve()
        }
    }
}
