import SwiftUI
import PhotosUI

// MARK: - PhotoUploadView

/// Final onboarding step: the user selects a hero photo of their boat.
/// When a photo is chosen, the dominant color is extracted and displayed
/// as a dynamic accent. Tapping "Complete Setup" persists the boat.
struct PhotoUploadView: View {

    // MARK: - Dependencies

    @Bindable var viewModel: OnboardingViewModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    // MARK: - State

    @State private var appeared = false
    @State private var previewImage: UIImage?

    // MARK: - Body

    var body: some View {
        ZStack {
            // ── Background ──────────────────────────────────────
            HelmColors.ambientGradient
                .ignoresSafeArea()

            // Subtle accent glow from dominant color
            if let accentColor = viewModel.dominantColor {
                RadialGradient(
                    colors: [accentColor.opacity(0.2), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: 300
                )
                .ignoresSafeArea()
                .animation(HelmAnimation.slow, value: viewModel.dominantColor != nil)
            }

            ScrollView {
                VStack(spacing: HelmSpacing.xl) {
                    headerSection
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 20)

                    photoPreviewArea
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 15)

                    photoPickerButton
                        .opacity(appeared ? 1 : 0)

                    accentColorPreview
                        .opacity(appeared ? 1 : 0)

                    completeButton
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 10)

                    skipButton
                        .opacity(appeared ? 1 : 0)

                    Spacer(minLength: HelmSpacing.xxl)
                }
                .padding(.horizontal, HelmSpacing.lg)
                .padding(.top, HelmSpacing.xl)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(String(localized: "Boat Photo"))
                    .font(HelmFonts.headline)
                    .foregroundStyle(HelmColors.pearl)
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        .onChange(of: viewModel.selectedPhoto) {
            Task {
                await viewModel.loadPhoto()
                if let data = viewModel.photoData, let uiImage = UIImage(data: data) {
                    withAnimation(HelmAnimation.smooth) {
                        previewImage = uiImage
                    }
                }
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                appeared = true
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: HelmSpacing.sm) {
            Image(systemName: "camera.fill")
                .font(.system(size: 36, weight: .light))
                .foregroundStyle(HelmColors.seafoam)
                .glowEffect(color: HelmColors.seafoam, radius: 14)

            Text(String(localized: "Add a Photo"))
                .font(HelmFonts.title2)
                .foregroundStyle(HelmColors.pearl)

            Text(String(localized: "Choose a hero photo of your boat"))
                .font(HelmFonts.callout)
                .foregroundStyle(HelmColors.moonlight.opacity(0.6))
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Photo Preview Area

    private var photoPreviewArea: some View {
        GlassCard(padding: 0) {
            ZStack {
                if let previewImage {
                    Image(uiImage: previewImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 240)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: HelmRadius.lg, style: .continuous))
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                } else {
                    // Placeholder
                    VStack(spacing: HelmSpacing.md) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 48, weight: .ultraLight))
                            .foregroundStyle(HelmColors.moonlight.opacity(0.3))

                        Text(String(localized: "No photo selected"))
                            .font(HelmFonts.callout)
                            .foregroundStyle(HelmColors.moonlight.opacity(0.4))
                    }
                    .frame(height: 240)
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }

    // MARK: - Photos Picker

    private var photoPickerButton: some View {
        PhotosPicker(
            selection: $viewModel.selectedPhoto,
            matching: .images,
            photoLibrary: .shared()
        ) {
            HStack(spacing: HelmSpacing.sm) {
                Image(systemName: previewImage == nil ? "photo.badge.plus" : "arrow.triangle.2.circlepath")
                    .font(.system(size: 15, weight: .semibold))
                Text(previewImage == nil
                     ? String(localized: "Choose from Library")
                     : String(localized: "Change Photo"))
                    .font(HelmFonts.headline)
            }
            .foregroundStyle(HelmColors.pearl)
            .padding(.horizontal, HelmSpacing.lg)
            .padding(.vertical, HelmSpacing.md - 2)
            .frame(maxWidth: .infinity)
            .background {
                ZStack {
                    Capsule(style: .continuous)
                        .fill(.ultraThinMaterial)
                    Capsule(style: .continuous)
                        .fill(HelmColors.deepOcean.opacity(0.30))
                }
            }
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(HelmColors.glassBorderGradient, lineWidth: 0.75)
            }
            .shadow(color: HelmColors.oceanBlue.opacity(0.35), radius: 10, x: 0, y: 4)
        }
    }

    // MARK: - Accent Color Preview

    @ViewBuilder
    private var accentColorPreview: some View {
        if let accentColor = viewModel.dominantColor {
            HStack(spacing: HelmSpacing.md) {
                Circle()
                    .fill(accentColor)
                    .frame(width: 28, height: 28)
                    .overlay {
                        Circle()
                            .strokeBorder(Color.white.opacity(0.3), lineWidth: 1)
                    }
                    .glowEffect(color: accentColor, radius: 8)

                Text(String(localized: "Accent color extracted from your photo"))
                    .font(HelmFonts.caption)
                    .foregroundStyle(HelmColors.moonlight.opacity(0.6))

                Spacer()
            }
            .padding(.horizontal, HelmSpacing.sm)
            .transition(.opacity.combined(with: .move(edge: .bottom)))
        }
    }

    // MARK: - Complete Setup Button

    private var completeButton: some View {
        GlassButton(
            String(localized: "Complete Setup"),
            icon: "checkmark.circle",
            isFullWidth: true
        ) {
            viewModel.createBoat(in: modelContext)
        }
    }

    // MARK: - Skip Button

    private var skipButton: some View {
        Button {
            viewModel.createBoat(in: modelContext)
        } label: {
            Text(String(localized: "Skip for Now"))
                .font(HelmFonts.subheadline)
                .foregroundStyle(HelmColors.moonlight.opacity(0.5))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview("Photo Upload") {
    NavigationStack {
        PhotoUploadView(viewModel: OnboardingViewModel())
            .modelContainer(for: Boat.self, inMemory: true)
    }
}
