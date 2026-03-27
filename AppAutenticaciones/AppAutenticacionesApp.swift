//
//  AppAutenticacionesApp.swift
//  AppAutenticaciones
//
//  Created by Rafael on 27/03/26.
//

import SwiftUI
import FirebaseCore

@main
struct AppAutenticacionesApp: App {
    init() {
        FirebaseApp.configure()  // Conecta la app con los servicios de Firebase
    }

    var body: some Scene { // Define la estructura visual principal de la app.
        WindowGroup { // Crea una o varias ventanas de la app
            ContentView()  // Primera pantalla
        }
    }
}
