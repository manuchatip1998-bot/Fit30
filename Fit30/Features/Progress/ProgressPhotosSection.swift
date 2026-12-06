//
//  ProgressPhotosSection.swift
//  Fit30
//
//  Weekly progress photos: import (PhotosPicker), pose tagging, before/after
//  comparison and a week-by-week grid.
//

import PhotosUI
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct ProgressPhotosSection: View {
    @Bindable var viewModel: ProgressViewModel
    @State private var pickerItem: PhotosPickerItem?
    @State private var photoToDelete: ProgressPhoto?

    private let columns = [
        GridItem(.flexible(), spacing: Theme.Spacing.xs),
        GridItem(.flexible(), spacing: Theme.Spacing.xs),
        GridItem(.flexible(), spacing: Theme.Spacing.xs)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(title: "Weekly Photos", subtitle: "Week \(viewModel.currentWeek) · same light, same pose, same time")

            addPhotoControls

            if viewModel.photos.isEmpty {
                ContentUnavailableView(
                    "No photos yet",
                    systemImage: "camera",
                    description: Text("Add a front, side and back photo every week. The mirror shows progress the scale can miss.")
                )
                .glassCard()
            } else {
                comparison
                ForEach(viewModel.photoWeeks) { week in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("Week \(week.week)")
                            .font(.subheadline.bold())
                            .accessibilityAddTraits(.isHeader)
                        LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                            ForEach(week.photos) { photo in
                                ProgressPhotoThumbnail(photo: photo, height: 150)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            photoToDelete = photo
                                        } label: {
                                            Label("Delete Photo", systemImage: "trash")
                                        }
                                    }
                                    .accessibilityAction(named: "Delete") { photoToDelete = photo }
                            }
                        }
                    }
                    .glassCard(padding: Theme.Spacing.s)
                }
            }
        }
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task {
                await viewModel.importPhoto(from: item)
                pickerItem = nil
            }
        }
        .confirmationDialog(
            "Delete this photo?",
            isPresented: Binding(
                get: { photoToDelete != nil },
                set: { if !$0 { photoToDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete Photo", role: .destructive) {
                if let photo = photoToDelete { viewModel.deletePhoto(photo) }
                photoToDelete = nil
            }
            Button("Cancel", role: .cancel) { photoToDelete = nil }
        } message: {
            Text("This permanently removes the photo from this device.")
        }
    }

    private var addPhotoControls: some View {
        // Computed outside the (Sendable) label closure.
        let title = viewModel.isImportingPhoto ? "Saving…" : "Add \(viewModel.newPhotoPose.displayName) Photo"
        return VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            Picker("Pose", selection: $viewModel.newPhotoPose) {
                ForEach(PhotoPose.allCases) { pose in
                    Text(pose.displayName).tag(pose)
                }
            }
            .pickerStyle(.segmented)

            PhotosPicker(selection: $pickerItem, matching: .images) {
                Label(title, systemImage: "camera.fill")
            }
            .buttonStyle(SecondaryButtonStyle())
            .disabled(viewModel.isImportingPhoto)
            .accessibilityHint("Choose a photo from your library for week \(viewModel.currentWeek)")
        }
        .glassCard(padding: Theme.Spacing.s)
    }

    @ViewBuilder
    private var comparison: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            HStack {
                Text("Before / After")
                    .font(.headline)
                Spacer()
                Picker("Compare pose", selection: $viewModel.comparisonPose) {
                    ForEach(PhotoPose.allCases) { pose in
                        Text(pose.displayName).tag(pose)
                    }
                }
                .pickerStyle(.menu)
            }

            if let pair = viewModel.comparisonPair {
                HStack(spacing: Theme.Spacing.s) {
                    comparisonColumn(title: "First", photo: pair.first)
                    comparisonColumn(title: "Latest", photo: pair.latest)
                }
            } else {
                Text("Add at least two \(viewModel.comparisonPose.displayName.lowercased()) photos to compare.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .glassCard(padding: Theme.Spacing.s)
    }

    private func comparisonColumn(title: String, photo: ProgressPhoto) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            ProgressPhotoThumbnail(photo: photo, height: 240, showsPose: false)
            Text("\(title) · Week \(photo.weekNumber)")
                .font(.caption.bold())
            Text(photo.date.formatted(date: .abbreviated, time: .omitted))
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// Lazily decodes and displays a stored progress photo.
struct ProgressPhotoThumbnail: View {
    let photo: ProgressPhoto
    var height: CGFloat = 140
    var showsPose = true

    @State private var image: UIImage?

    var body: some View {
        ZStack {
            Rectangle()
                .fill(Fit30Palette.surfaceElevated)
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "photo")
                    .font(.title2)
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.small, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: Theme.Radius.small, style: .continuous))
        .overlay(alignment: .bottomLeading) {
            if showsPose {
                Text(photo.pose.displayName)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(.black.opacity(0.55), in: Capsule())
                    .padding(6)
            }
        }
        .task(id: photo.date) {
            image = UIImage(data: photo.imageData)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(photo.pose.displayName) photo, week \(photo.weekNumber), \(photo.date.formatted(date: .abbreviated, time: .omitted))")
        .accessibilityAddTraits(.isImage)
    }
}

#Preview("Photos") {
    let container = AppContainer.preview()
    let viewModel = ProgressViewModel(container: container)
    viewModel.load()
    return ScrollView {
        ProgressPhotosSection(viewModel: viewModel)
            .padding()
    }
    .fit30ScreenBackground()
    .environment(container)
    .preferredColorScheme(.dark)
}
