import SwiftUI
import PhotosUI
import SwiftData

// MARK: - AddEquipmentView

/// A sheet-presented form for adding new equipment to a boat.
/// Uses glass-style components and the HELM design language.
struct AddEquipmentView: View {

    // MARK: - Environment

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    // MARK: - Dependencies

    @Bindable var viewModel: EquipmentViewModel
    let boat: Boat

    // MARK: - Local State

    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showingScannerPlaceholder = false
    @State private var saveAttempted = false
    @State private var appearAnimation = false

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ZStack {
                HelmColors.ambientGradient
                    .ignoresSafeArea()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: HelmSpacing.lg) {
                        photoSection
                        nameSection
                        categorySection
                        detailsSection
                        maintenanceRuleSection
                        saveSection
                    }
                    .padding(.horizontal, HelmSpacing.md)
                    .padding(.vertical, HelmSpacing.lg)
                }
            }
            .navigationTitle(String(localized: "Add Equipment"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Cancel")) {
                        viewModel.resetForm()
                        dismiss()
                    }
                    .foregroundStyle(HelmColors.moonlight)
                }
            }
            .onAppear {
                withAnimation(HelmAnimation.smooth.delay(0.1)) {
                    appearAnimation = true
                }
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        viewModel.newPhotoData = data
                    }
                }
            }
            .alert(
                String(localized: "Serial Number Scanner"),
                isPresented: $showingScannerPlaceholder
            ) {
                Button(String(localized: "OK"), role: .cancel) { }
            } message: {
                Text(String(localized: "OCR serial number scanning will be available in a future update."))
            }
        }
    }

    // MARK: - Photo Section

    private var photoSection: some View {
        GlassCard {
            VStack(spacing: HelmSpacing.md) {
                Text(String(localized: "Equipment Photo"))
                    .font(HelmFonts.headline)
                    .foregroundStyle(HelmColors.pearl)
                    .frame(maxWidth: .infinity, alignment: .leading)

                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    if let data = viewModel.newPhotoData, let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 200)
                            .clipShape(RoundedRectangle(cornerRadius: HelmRadius.md, style: .continuous))
                            .overlay(alignment: .bottomTrailing) {
                                Image(systemName: "pencil.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundStyle(HelmColors.seafoam)
                                    .padding(HelmSpacing.sm)
                            }
                    } else {
                        photoPlaceholder
                    }
                }
            }
        }
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 15)
    }

    private var photoPlaceholder: some View {
        VStack(spacing: HelmSpacing.md) {
            ZStack {
                Circle()
                    .fill(HelmColors.oceanBlue.opacity(0.15))
                    .frame(width: 72, height: 72)

                Image(systemName: "camera.fill")
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(HelmColors.oceanBlue)
            }

            Text(String(localized: "Tap to add a photo"))
                .font(HelmFonts.callout)
                .foregroundStyle(HelmColors.moonlight.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 160)
        .background {
            RoundedRectangle(cornerRadius: HelmRadius.md, style: .continuous)
                .fill(HelmColors.deepOcean.opacity(0.3))
                .strokeBorder(
                    HelmColors.moonlight.opacity(0.15),
                    style: StrokeStyle(lineWidth: 1.5, dash: [8, 6])
                )
        }
    }

    // MARK: - Name Section

    private var nameSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: HelmSpacing.sm) {
                Text(String(localized: "Name"))
                    .font(HelmFonts.headline)
                    .foregroundStyle(HelmColors.pearl)

                TextField(
                    String(localized: "Equipment name"),
                    text: $viewModel.newName
                )
                .font(HelmFonts.body)
                .foregroundStyle(HelmColors.pearl)
                .padding(.horizontal, HelmSpacing.md)
                .padding(.vertical, HelmSpacing.sm + 2)
                .background {
                    RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous)
                        .fill(HelmColors.midnight.opacity(0.4))
                }
                .overlay {
                    RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous)
                        .strokeBorder(
                            showNameError ? HelmColors.coral.opacity(0.6) : HelmColors.glassBorderGradient,
                            lineWidth: 0.75
                        )
                }

                if showNameError {
                    Text(String(localized: "Equipment name is required"))
                        .font(HelmFonts.caption)
                        .foregroundStyle(HelmColors.coral)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
        }
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 15)
        .animation(HelmAnimation.snappy.delay(0.05), value: appearAnimation)
    }

    private var showNameError: Bool {
        saveAttempted && viewModel.newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Category Section

    private var categorySection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: HelmSpacing.sm) {
                Text(String(localized: "Category"))
                    .font(HelmFonts.headline)
                    .foregroundStyle(HelmColors.pearl)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: HelmSpacing.sm) {
                        ForEach(EquipmentCategory.allCases) { category in
                            CategoryChip(
                                category: category,
                                isSelected: viewModel.newCategory == category
                            )
                            .onTapGesture {
                                withAnimation(HelmAnimation.snappy) {
                                    viewModel.newCategory = category
                                }
                            }
                        }
                    }
                    .padding(.vertical, HelmSpacing.xs)
                }
            }
        }
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 15)
        .animation(HelmAnimation.snappy.delay(0.1), value: appearAnimation)
    }

    // MARK: - Details Section

    private var detailsSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: HelmSpacing.md) {
                Text(String(localized: "Details"))
                    .font(HelmFonts.headline)
                    .foregroundStyle(HelmColors.pearl)

                formField(
                    label: String(localized: "Brand / Manufacturer"),
                    text: $viewModel.newBrand,
                    placeholder: String(localized: "e.g. Yamaha")
                )

                formField(
                    label: String(localized: "Model"),
                    text: $viewModel.newModelName,
                    placeholder: String(localized: "e.g. F350")
                )

                HStack(spacing: HelmSpacing.sm) {
                    VStack(alignment: .leading, spacing: HelmSpacing.xs) {
                        Text(String(localized: "Serial Number"))
                            .font(HelmFonts.caption)
                            .foregroundStyle(HelmColors.moonlight.opacity(0.7))

                        TextField(
                            String(localized: "Serial number"),
                            text: $viewModel.newSerialNumber
                        )
                        .font(HelmFonts.data)
                        .foregroundStyle(HelmColors.pearl)
                        .padding(.horizontal, HelmSpacing.md)
                        .padding(.vertical, HelmSpacing.sm + 2)
                        .background {
                            RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous)
                                .fill(HelmColors.midnight.opacity(0.4))
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous)
                                .strokeBorder(HelmColors.glassBorderGradient, lineWidth: 0.75)
                        }
                    }

                    VStack(alignment: .leading, spacing: HelmSpacing.xs) {
                        Text(" ")
                            .font(HelmFonts.caption)

                        Button {
                            showingScannerPlaceholder = true
                        } label: {
                            HStack(spacing: HelmSpacing.xs) {
                                Image(systemName: "viewfinder")
                                    .font(.system(size: 14, weight: .medium))
                                Text(String(localized: "Scan"))
                                    .font(HelmFonts.caption2)
                            }
                            .foregroundStyle(HelmColors.seafoam)
                            .padding(.horizontal, HelmSpacing.md)
                            .padding(.vertical, HelmSpacing.sm + 2)
                            .background {
                                RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous)
                                    .fill(HelmColors.seafoam.opacity(0.1))
                            }
                            .overlay {
                                RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous)
                                    .strokeBorder(HelmColors.seafoam.opacity(0.3), lineWidth: 0.75)
                            }
                        }
                    }
                }
            }
        }
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 15)
        .animation(HelmAnimation.snappy.delay(0.15), value: appearAnimation)
    }

    // MARK: - Maintenance Rule Section

    private var maintenanceRuleSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: HelmSpacing.md) {
                Text(String(localized: "Maintenance Schedule"))
                    .font(HelmFonts.headline)
                    .foregroundStyle(HelmColors.pearl)

                // Rule type picker
                VStack(alignment: .leading, spacing: HelmSpacing.sm) {
                    Text(String(localized: "Rule Type"))
                        .font(HelmFonts.caption)
                        .foregroundStyle(HelmColors.moonlight.opacity(0.7))

                    HStack(spacing: HelmSpacing.sm) {
                        ForEach(MaintenanceRuleType.allCases) { ruleType in
                            ruleTypeChip(ruleType)
                        }
                    }
                }

                // Interval pickers based on rule type
                if viewModel.newMaintenanceRuleType == .dateBased
                    || viewModel.newMaintenanceRuleType == .both {
                    dateIntervalPicker
                }

                if viewModel.newMaintenanceRuleType == .counterBased
                    || viewModel.newMaintenanceRuleType == .both {
                    hoursIntervalPicker
                }
            }
        }
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 15)
        .animation(HelmAnimation.snappy.delay(0.2), value: appearAnimation)
    }

    private func ruleTypeChip(_ ruleType: MaintenanceRuleType) -> some View {
        let isSelected = viewModel.newMaintenanceRuleType == ruleType

        return Button {
            withAnimation(HelmAnimation.snappy) {
                viewModel.newMaintenanceRuleType = ruleType
            }
        } label: {
            Text(ruleType.displayName)
                .font(HelmFonts.caption2)
                .foregroundStyle(isSelected ? HelmColors.midnight : HelmColors.pearl)
                .padding(.horizontal, HelmSpacing.md)
                .padding(.vertical, HelmSpacing.sm)
                .background {
                    Capsule(style: .continuous)
                        .fill(isSelected ? HelmColors.seafoam : HelmColors.deepOcean.opacity(0.5))
                }
                .overlay {
                    Capsule(style: .continuous)
                        .strokeBorder(
                            isSelected ? Color.clear : HelmColors.glassBorderGradient,
                            lineWidth: 0.75
                        )
                }
        }
    }

    private var dateIntervalPicker: some View {
        VStack(alignment: .leading, spacing: HelmSpacing.sm) {
            Text(String(localized: "Service Interval (Months)"))
                .font(HelmFonts.caption)
                .foregroundStyle(HelmColors.moonlight.opacity(0.7))

            HStack(spacing: HelmSpacing.md) {
                ForEach([3, 6, 12, 24], id: \.self) { months in
                    let isSelected = viewModel.newMaintenanceIntervalMonths == months

                    Button {
                        withAnimation(HelmAnimation.snappy) {
                            viewModel.newMaintenanceIntervalMonths = months
                        }
                    } label: {
                        Text(String(localized: "\(months)mo"))
                            .font(HelmFonts.data)
                            .foregroundStyle(isSelected ? HelmColors.midnight : HelmColors.pearl)
                            .frame(width: 56, height: 40)
                            .background {
                                RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous)
                                    .fill(isSelected ? HelmColors.seafoam : HelmColors.deepOcean.opacity(0.5))
                            }
                            .overlay {
                                RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous)
                                    .strokeBorder(
                                        isSelected ? Color.clear : HelmColors.glassBorderGradient,
                                        lineWidth: 0.75
                                    )
                            }
                    }
                }

                Spacer()
            }
        }
        .transition(.opacity.combined(with: .move(edge: .top)))
    }

    private var hoursIntervalPicker: some View {
        VStack(alignment: .leading, spacing: HelmSpacing.sm) {
            Text(String(localized: "Service Interval (Engine Hours)"))
                .font(HelmFonts.caption)
                .foregroundStyle(HelmColors.moonlight.opacity(0.7))

            HStack(spacing: HelmSpacing.md) {
                ForEach([50, 100, 250, 500], id: \.self) { hours in
                    let isSelected = viewModel.newMaintenanceIntervalHours == hours

                    Button {
                        withAnimation(HelmAnimation.snappy) {
                            viewModel.newMaintenanceIntervalHours = hours
                        }
                    } label: {
                        Text(String(localized: "\(hours)h"))
                            .font(HelmFonts.data)
                            .foregroundStyle(isSelected ? HelmColors.midnight : HelmColors.pearl)
                            .frame(width: 56, height: 40)
                            .background {
                                RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous)
                                    .fill(isSelected ? HelmColors.amber : HelmColors.deepOcean.opacity(0.5))
                            }
                            .overlay {
                                RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous)
                                    .strokeBorder(
                                        isSelected ? Color.clear : HelmColors.glassBorderGradient,
                                        lineWidth: 0.75
                                    )
                            }
                    }
                }

                Spacer()
            }
        }
        .transition(.opacity.combined(with: .move(edge: .top)))
    }

    // MARK: - Save Section

    private var saveSection: some View {
        VStack(spacing: HelmSpacing.md) {
            GlassButton(
                String(localized: "Save Equipment"),
                icon: "checkmark.circle",
                variant: .primary,
                isFullWidth: true
            ) {
                saveAttempted = true
                guard viewModel.isFormValid else { return }
                viewModel.addEquipment(to: boat, in: modelContext)
                dismiss()
            }
            .padding(.horizontal, HelmSpacing.md)

            if !viewModel.isFormValid && saveAttempted {
                Text(String(localized: "Please fill in all required fields"))
                    .font(HelmFonts.caption)
                    .foregroundStyle(HelmColors.coral)
                    .transition(.opacity)
            }
        }
        .padding(.top, HelmSpacing.sm)
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 15)
        .animation(HelmAnimation.snappy.delay(0.25), value: appearAnimation)
    }

    // MARK: - Reusable Form Field

    private func formField(
        label: String,
        text: Binding<String>,
        placeholder: String
    ) -> some View {
        VStack(alignment: .leading, spacing: HelmSpacing.xs) {
            Text(label)
                .font(HelmFonts.caption)
                .foregroundStyle(HelmColors.moonlight.opacity(0.7))

            TextField(placeholder, text: text)
                .font(HelmFonts.body)
                .foregroundStyle(HelmColors.pearl)
                .padding(.horizontal, HelmSpacing.md)
                .padding(.vertical, HelmSpacing.sm + 2)
                .background {
                    RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous)
                        .fill(HelmColors.midnight.opacity(0.4))
                }
                .overlay {
                    RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous)
                        .strokeBorder(HelmColors.glassBorderGradient, lineWidth: 0.75)
                }
        }
    }
}

// MARK: - Category Chip

private struct CategoryChip: View {

    let category: EquipmentCategory
    let isSelected: Bool

    var body: some View {
        HStack(spacing: HelmSpacing.xs) {
            Image(systemName: category.systemImage)
                .font(.system(size: 12, weight: .medium))

            Text(category.displayName)
                .font(HelmFonts.caption2)
                .lineLimit(1)
        }
        .foregroundStyle(isSelected ? HelmColors.midnight : HelmColors.pearl)
        .padding(.horizontal, HelmSpacing.md)
        .padding(.vertical, HelmSpacing.sm)
        .background {
            Capsule(style: .continuous)
                .fill(isSelected ? HelmColors.seafoam : HelmColors.deepOcean.opacity(0.5))
        }
        .overlay {
            Capsule(style: .continuous)
                .strokeBorder(
                    isSelected ? Color.clear : HelmColors.glassBorderGradient,
                    lineWidth: 0.75
                )
        }
        .shadow(
            color: isSelected ? HelmColors.seafoam.opacity(0.3) : Color.clear,
            radius: isSelected ? 6 : 0
        )
    }
}

// MARK: - Preview

#Preview("Add Equipment") {
    AddEquipmentView(
        viewModel: EquipmentViewModel(),
        boat: Boat(name: "Sea Spirit", model: "Azimut 55", year: 2023)
    )
    .preferredColorScheme(.dark)
}
