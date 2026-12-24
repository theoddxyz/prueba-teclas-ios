// EL TECLADO (la Mac, y cualquier teclado enchufado a un iPad o un iPhone): las mismas teclas de la web.
//   A S D W rotan · las flechas mueven · la barra suelta · Q y E giran la cámara · 2 mira desde arriba
// Una app de iPhone y iPad corre en las Mac con procesador de Apple sin versión aparte:
// https://developer.apple.com/documentation/apple-silicon/running-your-ios-apps-in-macos
import UIKit
import GameController

// ¿es una computadora? (sin cara: se juega con el teclado y el mouse)
let ES_MAC: Bool = {
	#if targetEnvironment(simulator)
	if ProcessInfo.processInfo.environment["T3_TECLADO"] != nil { return true }      // (la prueba automática)
	#endif
	return ProcessInfo.processInfo.isiOSAppOnMac
}()

var TECLAS_VISTAS = "", TECLAS_CUANTAS = 0, RECLAMOS = 0      // (sólo para la prueba automática: qué llegó y por dónde)
private func anota(_ s: String) {
	#if targetEnvironment(simulator)
	TECLAS_CUANTAS += 1; TECLAS_VISTAS = String((TECLAS_VISTAS + " " + s).suffix(90))
	#endif
}

private var abajo = Set<UIKeyboardHIDUsage>()      // (las que se están apretando)
private var repite: Timer?

extension JuegoVC {
	// Enter, Escape, la barra y las flechas se las queda el sistema para recorrer botones, salvo que se pidan con prioridad:
	// https://developer.apple.com/documentation/uikit/uikeycommand/wantspriorityoversystembehavior
	// Cada tecla se atiende apenas llega (pressesBegan) y no sigue viaje; el comando queda de respaldo, por si el sistema
	// la entrega sólo por ese lado. Las flechas mantenidas repiten, como en la web; la barra no.
	private static let especiales: [(String, UIKeyboardHIDUsage)] = [
		(UIKeyCommand.inputLeftArrow, .keyboardLeftArrow), (UIKeyCommand.inputRightArrow, .keyboardRightArrow),
		(UIKeyCommand.inputUpArrow, .keyboardUpArrow), (UIKeyCommand.inputDownArrow, .keyboardDownArrow),
		(" ", .keyboardSpacebar), ("\r", .keyboardReturnOrEnter), (UIKeyCommand.inputEscape, .keyboardEscape)]
	private static let comandos: [UIKeyCommand] = especiales.map {
		let c = UIKeyCommand(input: $0.0, modifierFlags: [], action: #selector(JuegoVC.especial(_:)))
		c.wantsPriorityOverSystemBehavior = true; return c
	}
	// (si están escribiendo en la página, las teclas son de ella)
	override var keyCommands: [UIKeyCommand]? { isFirstResponder ? JuegoVC.comandos : nil }
	// (mantenida, la barra soltaría una pieza tras otra: vale una sola vez hasta que se levanta el dedo)
	func barraArriba() { if barraAbajo, !(GCKeyboard.coalesced?.keyboardInput?.button(forKeyCode: .spacebar)?.isPressed ?? false) { barraAbajo = false } }
	@objc func especial(_ c: UIKeyCommand) {
		anota("c\(c.input?.unicodeScalars.first?.value ?? 0)")
		if let e = JuegoVC.especiales.first(where: { $0.0 == c.input }), !abajo.contains(e.1) { _ = tecla(e.1, e.0) }
	}
	override func pressesBegan(_ ps: Set<UIPress>, with e: UIPressesEvent?) {
		var ajenas = Set<UIPress>(); repite?.invalidate()
		for p in ps {
			anota("p\(p.key?.keyCode.rawValue ?? -1)")
			if let k = p.key, isFirstResponder, let x = JuegoVC.especiales.first(where: { $0.1 == k.keyCode }) {
				abajo.insert(x.1); _ = tecla(x.1, x.0)
				if enPartida, [.keyboardLeftArrow, .keyboardRightArrow, .keyboardUpArrow, .keyboardDownArrow].contains(x.1) {
					let t = Timer(fire: Date() + 0.4, interval: 0.07, repeats: true) { [weak self] t in
						guard let s = self, s.enPartida, abajo.contains(x.1) else { t.invalidate(); return }
						_ = s.tecla(x.1, x.0)
					}
					RunLoop.main.add(t, forMode: .common); repite = t
				}
				continue
			}
			if let k = p.key, isFirstResponder, k.modifierFlags.isDisjoint(with: [.command, .control, .alternate]),
			   tecla(k.keyCode, k.characters) { continue }
			ajenas.insert(p)
		}
		if !ajenas.isEmpty { super.pressesBegan(ajenas, with: e) }
	}

	private func suelta(_ ps: Set<UIPress>) { for p in ps { if let k = p.key { abajo.remove(k.keyCode) } }; if abajo.isEmpty { repite?.invalidate() } }
	override func pressesEnded(_ ps: Set<UIPress>, with e: UIPressesEvent?) { suelta(ps); super.pressesEnded(ps, with: e) }
	override func pressesCancelled(_ ps: Set<UIPress>, with e: UIPressesEvent?) { suelta(ps); super.pressesCancelled(ps, with: e) }

	func tecla(_ k: UIKeyboardHIDUsage, _ letra: String) -> Bool {
		guard enPartida else { return teclaPagina(k, letra) }
		if cambiando { return true }
		switch k {
		case .keyboardQ: t3.girarCamara(-1)
		case .keyboardE: t3.girarCamara(1)
		case .keyboard2: t3.camaraCenital()
		case .keyboardEscape: if bandeja.abierta { bandeja.alternar() }
		case .keyboardLeftArrow: t3.move(-1, 0)
		case .keyboardRightArrow: t3.move(1, 0)
		case .keyboardUpArrow: t3.move(0, 1)
		case .keyboardDownArrow: t3.move(0, -1)
		case .keyboardA: t3.rotate("rueda", -1)
		case .keyboardD: t3.rotate("rueda", 1)
		case .keyboardS: t3.rotate("vuelco", 1)
		case .keyboardW: t3.rotate("vuelco", -1)
		case .keyboardSpacebar: if !barraAbajo, t3.running, t3.cur != nil { barraAbajo = true; t3.hardDrop() }
		default: return false
		}
		return true
	}
	// la portada, el nombre y la tabla son de la página: las teclas se le pasan
	private func teclaPagina(_ k: UIKeyboardHIDUsage, _ letra: String) -> Bool {
		let n: String
		switch k {
		case .keyboardReturnOrEnter, .keypadEnter, .keyboardReturn: n = "Enter"
		case .keyboardEscape: n = "Escape"
		case .keyboardDeleteOrBackspace: n = "Backspace"
		default: guard letra.count == 1 else { return false }; n = letra
		}
		guard webLista, let j = try? JSONSerialization.data(withJSONObject: [n]), let s = String(data: j, encoding: .utf8) else { return false }
		web.evaluateJavaScript("tecla(\(s)[0])", completionHandler: nil)
		return true
	}
}
