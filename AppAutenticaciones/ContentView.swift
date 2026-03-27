//
//  ContentView.swift
//  AppAutenticaciones
//
//  Created by Rafael on 27/03/26.
//

import SwiftUI
import FirebaseAuth // Maneja login/logout.

struct ContentView: View {  // Recordatorio: En MVVM, View solo maneja UI
    @StateObject private var authVM = AuthViewModel() // Crea y mantiene una instancia de tu ViewModel.

    var body: some View {
        Group { // Agrupa vistas
            if let user = authVM.user { // Si authVM.user existe → usuario logueado
                VStack(spacing: 20) { // UI cuando el usuario está autenticado
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.green)

                    Text("¡Bienvenido!")
                        .font(.title.bold())

                    Text(user.email ?? "Sin email") // Muestra el email del usuario (si existe)
                        .foregroundColor(.secondary)

                    Button("Cerrar sesión") {
                        authVM.signOut() // Llama a signOut() del ViewModel
                    }
                    .foregroundColor(.red)
                    .padding(.top)
                }
                .padding()
            } else { // Si es nil → mostrar login
                VStack(spacing: 24) {// UI cuando el usuario NO está autenticado
                    Spacer()

                    Image(systemName: "flame.fill")
                        .font(.system(size: 70))
                        .foregroundColor(.orange)

                    Text("Mi App")
                        .font(.largeTitle.bold())

                    Spacer()

                    if authVM.isLoading {
                        ProgressView() // Muestra spinner mientras inicia sesión
                    } else {
                        GoogleSignInButton {
                            Task { await authVM.signInWithGoogle() } // Ejecuta una tarea async. Llama a signInWithGoogle()
                        }
                        .padding(.horizontal)
                    }

                    if let error = authVM.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    Spacer()
                }
            }
        }
    }
}
