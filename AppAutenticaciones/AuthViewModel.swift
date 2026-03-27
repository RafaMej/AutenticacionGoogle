//
//  AuthViewModel.swift
//  AppAutenticaciones
//
//  Created by Rafael on 27/03/26.
//

import SwiftUI
import FirebaseAuth
import GoogleSignIn
import FirebaseCore // acceso a configuración (FirebaseApp)
import Combine  // necesario para ObservableObject

@MainActor // garantiza que todo se ejecute en el hilo principal (UI segura)
class AuthViewModel: ObservableObject { /* Permite que la UI reaccione a cambios.
                                         Recordatorio: En MVVM, ViewModel maneja lógica de la UI.
                                         */
    // Estados reactivos
    @Published var user: User?
    @Published var errorMessage: String?
    @Published var isLoading = false

    private var authListener: AuthStateDidChangeListenerHandle? // Guarda un "escuchador" de Firebase.
    
    /*Firebase avisa cuando:
    - el usuario inicia sesión
    - cierra sesión*/
    init() {
           authListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
               Task { @MainActor in
                   self?.user = user // Se actualiza
               }
           }
       }
       func removeListener() { // Limpia el listener para evitar fugas de memoria
           if let listener = authListener {
               Auth.auth().removeStateDidChangeListener(listener)
               authListener = nil
           }
       }

    func signInWithGoogle() async { // Es una función asíncrona (async), o sea no bloquea la UI.
        isLoading = true // Activa spinner
        defer { isLoading = false } // defer asegura que se apague al final (éxito o error)

        guard let clientID = FirebaseApp.app()?.options.clientID// Obtiene configuración desde Firebase (Client ID)
        else {
            errorMessage = "Firebase no configurado."
            return
        }

        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config // Conecta Google Sign-In con tu proyecto Firebase

        // Obtener controlador de la app
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootVC = windowScene.windows.first?.rootViewController else {
            errorMessage = "No se encontró la ventana."
            return
        }

        do {
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootVC) // Abre la UI de Google. Usuario selecciona cuenta
            guard let idToken = result.user.idToken?.tokenString else { return } // idToken identifica al usuario
            let credential = GoogleAuthProvider.credential(// Convierte tokens de Google → formato Firebase
                withIDToken: idToken,
                accessToken: result.user.accessToken.tokenString //  accessToken da acceso temporal
            )
            try await Auth.auth().signIn(with: credential)
            /* Firebase valida usuario
            Dispara el listener
            user se actualiza
            UI cambia automáticamente */
        }
        catch {
            errorMessage = error.localizedDescription
        } // Cualquier fallo → se muestra en pantalla
    }

    func signOut() {
        try? Auth.auth().signOut()
        GIDSignIn.sharedInstance.signOut()
    }
    /*
     Hace dos cosas:
     Cierra sesión en Firebase
     Cierra sesión en Google
     */
}
