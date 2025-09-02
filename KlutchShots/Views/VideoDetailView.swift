//
//  VideoDetailView.swift
//  KlutchShots
//
//  Created by Efrén Pérez Bernabe on 31/08/25.
//

import SwiftUI
import AVKit

struct VideoDetailView: View {
    @StateObject var viewModel: VideoDetailViewModel

    var body: some View {
        VStack(spacing: 16) {
            VideoPlayer(player: viewModel.player)
                .frame(height: 230)

            // Título + badge "Offline"
            HStack(spacing: 8) {
                Text(viewModel.video.title)
                    .font(.title3.bold())
                    .frame(maxWidth: .infinity, alignment: .leading)

                if viewModel.isDownloaded {
                    Label("Offline", systemImage: "checkmark.circle.fill")
                        .font(.footnote.bold())
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Color.green.opacity(0.15), in: Capsule())
                        .accessibilityLabel("Disponible sin conexión")
                }
            }
            .padding(.horizontal)

            controls   // <- aquí está el botón que cambia según el estado

            ScrollView {
                Text(viewModel.video.description)
                    .padding(.horizontal)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Spacer()
        }
        .navigationTitle(viewModel.video.author)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Revalida por si el archivo se descargó/borró fuera de esta vista
            viewModel.refreshDownloadState()
        }
    }

    @ViewBuilder
    private var controls: some View {
        HStack(spacing: 12) {
            // Play/Pause siempre
            Button {
                viewModel.player.rate == 0 ? viewModel.play() : viewModel.pause()
            } label: {
                Label(viewModel.player.rate == 0 ? "Play" : "Pause",
                      systemImage: viewModel.player.rate == 0 ? "play.fill" : "pause.fill")
            }

            // Estado de descarga:
            if viewModel.isDownloaded {
                Label("Descargado", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else if viewModel.downloadProgress > 0 && viewModel.downloadProgress < 1 {
                // Mostramos progreso + cancelar
                ProgressView(value: viewModel.downloadProgress)
                    .frame(maxWidth: 120)
                Button(role: .cancel) {
                    viewModel.cancelDownload()
                } label: {
                    Label("Cancelar", systemImage: "xmark.circle.fill")
                }
            } else {
                // Aún no descargado: botón Descargar
                Button {
                    viewModel.startDownload()
                } label: {
                    Label("Download", systemImage: "arrow.down.circle.fill")
                }
            }
        }
        .padding(.horizontal)
    }
}
