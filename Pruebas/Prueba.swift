import XCTest

final class TeclasTest: XCTestCase {
	let app = XCUIApplication()
	func v(_ i: Int) -> Int { Int(app.staticTexts["estado"].label.components(separatedBy: "|")[i]) ?? -999 }
	func cambia(_ que: String, _ i: Int, _ d: Int, _ f: () -> Void) {
		let a = v(i); f(); usleep(700_000); let b = v(i)
		print("PRUEBA \(b - a == d ? "bien" : "MAL"): \(que), esperaba \(d) y dio \(b - a) · \(app.staticTexts["estado"].label)")
		XCTAssertEqual(b - a, d, que)
	}
	func testTeclas() {
		continueAfterFailure = true
		for vuelta in 1...3 {
			app.launchEnvironment = ["T3_TECLADO": "1"]; app.launch()
			XCTAssert(app.staticTexts["estado"].waitForExistence(timeout: 60)); sleep(4)
			cambia("\(vuelta) Enter arranca", 1, 1) { app.typeKey(vuelta == 2 ? "\n" : XCUIKeyboardKey.return.rawValue, modifierFlags: []) }
			// (si Enter falla, la partida arranca igual, así las demás teclas se prueban aparte)
			if v(1) != 1 { app.terminate(); app.launchEnvironment["JUGANDO"] = "1"; app.launch(); _ = app.staticTexts["estado"].waitForExistence(timeout: 60); sleep(4) }
			for n in 1...2 {
				let q = "\(vuelta).\(n) "
				cambia(q + "izquierda", 2, -1) { app.typeKey(.leftArrow, modifierFlags: []) }
				cambia(q + "derecha", 2, 1) { app.typeKey(.rightArrow, modifierFlags: []) }
				cambia(q + "arriba", 3, 1) { app.typeKey(.upArrow, modifierFlags: []) }
				cambia(q + "abajo", 3, -1) { app.typeKey(.downArrow, modifierFlags: []) }
				for l in ["a", "s", "d", "w"] { cambia(q + l, 4, 1) { app.typeKey(l, modifierFlags: []) } }
				cambia(q + "e", 5, 1) { app.typeKey("e", modifierFlags: []) }
				cambia(q + "q", 5, -1) { app.typeKey("q", modifierFlags: []) }
				cambia(q + "2", 6, 1) { app.typeKey("2", modifierFlags: []) }
				cambia(q + "barra", 7, 1) { app.typeKey(.space, modifierFlags: []) }
			}
			app.terminate()
		}
	}
}
