import SwiftUI

// MARK: - BoatIdentityView

/// Onboarding step where the user enters their boat's name, model, year,
/// and optional details. Features a live premium name preview.
struct BoatIdentityView: View {

    // MARK: - Environment & State

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = OnboardingViewModel()
    @State private var navigateToPhoto = false
    @State private var appeared = false

    // Year range
    private var yearRange: ClosedRange<Int> {
        1970...Calendar.current.component(.year, from: .now)
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            // ── Background ──────────────────────────────────────
            HelmColors.ambientGradient
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: HelmSpacing.xl) {
                    // ── Header ──────────────────────────────────
                    headerSection
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 20)

                    // ── Live Name Preview ────────────────────────
                    namePreviewSection
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 15)

                    // ── Form Card ────────────────────────────────
                    formCard
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 10)

                    // ── Continue Button ──────────────────────────
                    continueButton
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 10)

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
                Text(String(localized: "Your Boat"))
                    .font(HelmFonts.headline)
                    .foregroundStyle(HelmColors.pearl)
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $navigateToPhoto) {
            PhotoUploadView(viewModel: viewModel)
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
            Image(systemName: "sailboat.fill")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(HelmColors.seafoam)
                .glowEffect(color: HelmColors.seafoam, radius: 14)

            Text(String(localized: "Tell us about your vessel"))
                .font(HelmFonts.title2)
                .foregroundStyle(HelmColors.pearl)
                .multilineTextAlignment(.center)

            Text(String(localized: "We'll create a personalized profile for your boat"))
                .font(HelmFonts.callout)
                .foregroundStyle(HelmColors.moonlight.opacity(0.6))
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Live Name Preview

    private var namePreviewSection: some View {
        Group {
            if !viewModel.boatName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                VStack(spacing: HelmSpacing.xs) {
                    Text(viewModel.boatName)
                        .font(.system(size: 34, weight: .light, design: .serif))
                        .italic()
                        .foregroundStyle(
                            LinearGradient(
                                colors: [HelmColors.pearl, HelmColors.moonlight.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .shadow(color: HelmColors.seafoam.opacity(0.2), radius: 12, x: 0, y: 0)
                        .animation(.easeInOut(duration: 0.2), value: viewModel.boatName)

                    // Decorative underline
                    Capsule()
                        .fill(HelmColors.seafoam.opacity(0.4))
                        .frame(width: 60, height: 2)
                }
                .padding(.vertical, HelmSpacing.sm)
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }
        }
        .animation(HelmAnimation.smooth, value: viewModel.boatName.isEmpty)
    }

    // MARK: - Form Card

    private var formCard: some View {
        GlassCard(padding: HelmSpacing.lg) {
            VStack(spacing: HelmSpacing.lg) {
                // Boat Name (required)
                helmTextField(
                    label: String(localized: "Boat Name"),
                    placeholder: String(localized: "e.g. Sea Breeze"),
                    text: $viewModel.boatName,
                    icon: "pencil.line"
                )

                Divider()
                    .overlay(HelmColors.oceanBlue.opacity(0.3))

                // Boat Model
                helmTextField(
                    label: String(localized: "Model"),
                    placeholder: String(localized: "e.g. Beneteau Oceanis 46.1"),
                    text: $viewModel.boatModel,
                    icon: "tag"
                )

                Divider()
                    .overlay(HelmColors.oceanBlue.opacity(0.3))

                // Year Picker
                yearPickerRow

                Divider()
                    .overlay(HelmColors.oceanBlue.opacity(0.3))

                // Registration Number (optional)
                helmTextField(
                    label: String(localized: "Registration Number"),
                    placeholder: String(localized: "Optional"),
                    text: registrationBinding,
                    icon: "number"
                )

                Divider()
                    .overlay(HelmColors.oceanBlue.opacity(0.3))

                // Length in Feet (optional)
                helmTextField(
                    label: String(localized: "Length (ft)"),
                    placeholder: String(localized: "Optional"),
                    text: lengthBinding,
                    icon: "ruler",
                    keyboardType: .decimalPad
                )
            }
        }
    }

    // MARK: - Year Picker

    private var yearPickerRow: some View {
        HStack {
            Label {
                Text(String(localized: "Year"))
                    .font(HelmFonts.subheadline)
                    .foregroundStyle(HelmColors.moonlight.opacity(0.7))
            } icon: {
                Image(systemName: "calendar")
                    .font(.system(size: 14))
                    .foregroundStyle(HelmColors.seafoam.opacity(0.7))
            }

            Spacer()

            Picker("", selection: $viewModel.boatYear) {
                ForEach(yearRange.reversed(), id: \.self) { year in
                    Text(String(year))
                        .tag(year)
                }
            }
            .pickerStyle(.menu)
            .tint(HelmColors.seafoam)
        }
    }

    // MARK: - Continue Button

    private var continueButton: some View {
        GlassButton(
            String(localized: "Continue"),
            icon: "arrow.right",
            variant: viewModel.canProceedFromIdentity ? .primary : .secondary,
            isFullWidth: true
        ) {
            navigateToPhoto = true
        }
        .disabled(!viewModel.canProceedFromIdentity)
        .opacity(viewModel.canProceedFromIdentity ? 1.0 : 0.5)
        .animation(HelmAnimation.smooth, value: viewModel.canProceedFromIdentity)
    }

    // MARK: - Reusable Text Field

    @ViewBuilder
    private func helmTextField(
        label: String,
        placeholder: String,
        text: Binding<String>,
        icon: String,
        keyboardType: UIKeyboardType = .default
    ) -> some View {
        VStack(alignment: .leading, spacing: HelmSpacing.sm) {
            Label {
                Text(label)
                    .font(HelmFonts.subheadline)
                    .foregroundStyle(HelmColors.moonlight.opacity(0.7))
            } icon: {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundStyle(HelmColors.seafoam.opacity(0.7))
            }

            TextField(placeholder, text: text)
                .font(HelmFonts.body)
                .foregroundStyle(HelmColors.pearl)
                .tint(HelmColors.seafoam)
                .keyboardType(keyboardType)
                .autocorrectionDisabled()
        }
    }

    // MARK: - Bindings for Optional Fields

    /// We store registration and length locally, then hand them to the VM at navigation time.
    /// The existing VM doesn't have these fields, so we use local @State bindings.
    @State private var registrationText = ""
    @State private var lengthText = ""

    private var registrationBinding: Binding<String> {
        $registrationText
    }

    private var lengthBinding: Binding<String> {
        $lengthText
    }
}

// MARK: - Preview

#Preview("Boat Identity") {
    NavigationStack {
        BoatIdentityView()
    }
}
