//
//  GoogleSignInButton.swift
//  AppAutenticaciones
//
//  Created by Rafael on 27/03/26.
//

import SwiftUI

struct GoogleSignInButton: View {
    var action: () -> Void // Es una función que se ejecuta cuando el usuario toca el botón. Tipo: () -> Void (no recibe parámetros y no retorna nada)


    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: "g.circle.fill")
                    .font(.title2)
                    .foregroundColor(.red)
                Text("Continuar con Google")
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
    }
}
