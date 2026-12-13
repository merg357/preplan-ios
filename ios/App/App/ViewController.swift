import UIKit
import Capacitor

/// Bridge view controller for Pre-Incident Planner. Registers the app-local
/// PrePlanBridgePlugin plugin before the page loads.
class ViewController: CAPBridgeViewController {
    override func capacitorDidLoad() {
        bridge?.registerPluginInstance(PrePlanBridgePlugin())
    }
}
