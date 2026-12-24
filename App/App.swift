// App mínima para probar Teclado.swift: un tablero de mentira que anota lo que le piden las teclas.
import UIKit
import WebKit

final class Tablero {
	var running = true, cur: Int? = 1, x = 0, z = 0, giros = 0, camara = 0, cenital = 0, sueltas = 0
	func girarCamara(_ d: Int) { camara += d }
	func camaraCenital() { cenital += 1 }
	func move(_ a: Int, _ b: Int) { x += a; z += b }
	func rotate(_ q: String, _ d: Int) { giros += 1 }
	func hardDrop() { sueltas += 1 }
}
final class BandejaVacia { var abierta = false; func alternar() { abierta.toggle() } }

@main final class AppDelegate: UIResponder, UIApplicationDelegate {
	var window: UIWindow?
	func application(_ a: UIApplication, didFinishLaunchingWithOptions o: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
		window = UIWindow(frame: UIScreen.main.bounds); window!.rootViewController = JuegoVC(); window!.makeKeyAndVisible(); return true
	}
}

final class JuegoVC: UIViewController, WKNavigationDelegate, WKScriptMessageHandler {
	let t3 = Tablero(), bandeja = BandejaVacia(), estado = UILabel()
	var web: WKWebView!, webLista = false, enPartida = false, cambiando = false, barraAbajo = false, reloj: CADisplayLink?
	override var canBecomeFirstResponder: Bool { true }
	override func shouldUpdateFocus(in c: UIFocusUpdateContext) -> Bool { !ES_MAC && super.shouldUpdateFocus(in: c) }
	override func viewDidLoad() {
		super.viewDidLoad()
		let cfg = WKWebViewConfiguration(); cfg.userContentController.add(self, name: "app")
		web = WKWebView(frame: view.bounds, configuration: cfg); web.navigationDelegate = self
		web.autoresizingMask = [.flexibleWidth, .flexibleHeight]; view.addSubview(web)
		web.loadHTMLString("<button autofocus style='font-size:40px'>Jugar</button><script>function tecla(n){if(n=='Enter')webkit.messageHandlers.app.postMessage(n)}</script>", baseURL: nil)
		estado.frame = CGRect(x: 20, y: 120, width: 900, height: 40); estado.accessibilityIdentifier = "estado"; view.addSubview(estado)
		reloj = CADisplayLink(target: self, selector: #selector(cuadro)); reloj!.add(to: .main, forMode: .common)
	}
	override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); becomeFirstResponder() }
	func webView(_ w: WKWebView, didFinish n: WKNavigation!) { webLista = true; if ProcessInfo.processInfo.environment["JUGANDO"] != nil { web.isUserInteractionEnabled = false; enPartida = true; becomeFirstResponder() } }
	func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) { web.isUserInteractionEnabled = false; enPartida = true; becomeFirstResponder() }
	@objc func cuadro() {
		if ES_MAC, !isFirstResponder { RECLAMOS += 1; becomeFirstResponder() }
		barraArriba()
		estado.text = "\(webLista ? 1 : 0)|\(enPartida ? 1 : 0)|\(t3.x)|\(t3.z)|\(t3.giros)|\(t3.camara)|\(t3.cenital)|\(t3.sueltas)|\(TECLAS_VISTAS)"
	}
}
