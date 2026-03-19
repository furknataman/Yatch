import SwiftUI
import SwiftData

// MARK: - EquipmentGridView

/// The main "Garage" screen displaying equipment categories as glass cards in a grid,
/// with a filterable list of individual equipment items below.
struct EquipmentGridView: View {

    // MARK: - Environment

    @Environment(\.modelContext) private var modelContext

    // MARK: - Dependencies

    let boat: Boat
    @Bindable var viewModel: EquipmentViewModel

    // MARK: - State

    @State private var showingDetail: Equipment?
    @State private var appearAnimation = false

    @Namespace private var heroNamespace

    // MARK: - Constants

    private let categoryColumns = [
        GridItem(.flexible(), spacing: HelmSpacing.md),
        GridItem(.flexible(), spacing: HelmSpacing.md)
    ]

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Background
            HelmColors.ambientGradient
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: HelmSpacing.lg) {
                    searchBarSection
                    statusSummaryRow
                    categoryGrid
                    equipmentListSection
                }
                .padding(.horizontal, HelmSpacing.md)
                .padding(.bottom, 100)
            }

            addButton
        }
        .navigationTitle(String(localized: "Garage"))
        .navigationBarTitleDisplayMode(.large)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {
            viewModel.loadEquipment(from: boat)
            withAnimation(HelmAnimation.smooth.delay(0.1)) {
                appearAnimation = true
            }
        }
        .sheet(isPresented: $viewModel.showingAddSheet) {
            AddEquipmentView(viewModel: viewModel, boat: boat)
        }
        .navigationDestination(item: $showingDetail) { equipment in
            EquipmentDetailView(equipment: equipment, boat: boat)
        }
    }

    // MARK: - Search Bar

    private var searchBarSection: some View {
        HStack(spacing: HelmSpacing.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(HelmColors.moonlight.opacity(0.5))

            TextField(
                String(localized: "Search equipment..."),
                text: $viewModel.searchText
            )
            .font(HelmFonts.body)
            .foregroundStyle(HelmColors.pearl)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)

            if !viewModel.searchText.isEmpty {
                Button {
                    withAnimation(HelmAnimation.snappy) {
                        viewModel.searchText = ""
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(HelmColors.moonlight.opacity(0.5))
                }
            }
        }
        .padding(.horizontal, HelmSpacing.md)
        .padding(.vertical, HelmSpacing.sm + 2)
        .background {
            Capsule(style: .continuous)
                .fill(.ultraThinMaterial)
            Capsule(style: .continuous)
                .fill(HelmColors.deepOcean.opacity(0.4))
        }
        .overlay {
            Capsule(style: .continuous)
                .strokeBorder(HelmColors.glassBorderGradient, lineWidth: 0.75)
        }
        .padding(.top, HelmSpacing.sm)
    }

    // MARK: - Status Summary

    private var statusSummaryRow: some View {
        let summary = viewModel.statusSummary

        return HStack(spacing: HelmSpacing.md) {
            StatusBadge(.good, text: String(localized: "\(summary.ok) OK"))
            StatusBadge(.warning, text: String(localized: "\(summary.dueSoon) Due Soon"))
            StatusBadge(.critical, text: String(localized: "\(summary.overdue) Overdue"))
            Spacer()
        }
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 10)
    }

    // MARK: - Category Grid

    private var categoryGrid: some View {
        VStack(alignment: .leading, spacing: HelmSpacing.md) {
            Text(String(localized: "Categories"))
                .font(HelmFonts.title3)
                .foregroundStyle(HelmColors.pearl)

            LazyVGrid(columns: categoryColumns, spacing: HelmSpacing.md) {
                ForEach(Array(EquipmentCategory.allCases.enumerated()), id: \.element.id) { index, category in
                    CategoryCardView(
                        category: category,
                        count: countForCategory(category),
                        worstStatus: worstStatusForCategory(category),
                        isSelected: viewModel.selectedCategory == category
                    )
                    .onTapGesture {
                        withAnimation(HelmAnimation.snappy) {
                            if viewModel.selectedCategory == category {
                                viewModel.selectedCategory = nil
                            } else {
                                viewModel.selectedCategory = category
                            }
                        }
                    }
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 20)
                    .animation(
                        HelmAnimation.snappy.delay(Double(index) * 0.06),
                        value: appearAnimation
                    )
                }
            }
        }
    }

    // MARK: - Equipment List

    @ViewBuilder
    private var equipmentListSection: some View {
        let items = viewModel.filteredEquipment

        VStack(alignment: .leading, spacing: HelmSpacing.md) {
            HStack {
                Text(String(localized: "Equipment"))
                    .font(HelmFonts.title3)
                    .foregroundStyle(HelmColors.pearl)

                Spacer()

                if let category = viewModel.selectedCategory {
                    Button {
                        withAnimation(HelmAnimation.snappy) {
                            viewModel.selectedCategory = nil
                        }
                    } label: {
                        HStack(spacing: HelmSpacing.xs) {
                            Text(category.displayName)
                                .font(HelmFonts.caption)
                            Image(systemName: "xmark")
                                .font(.system(size: 10, weight: .bold))
                        }
                        .foregroundStyle(HelmColors.seafoam)
                        .padding(.horizontal, HelmSpacing.sm)
                        .padding(.vertical, HelmSpacing.xs)
                        .background {
                            Capsule(style: .continuous)
                                .fill(HelmColors.seafoam.opacity(0.15))
                        }
                    }
                }
            }

            if items.isEmpty {
                emptyStateView
            } else {
                ForEach(items) { equipment in
                    EquipmentRowView(equipment: equipment)
                        .onTapGesture {
                            showingDetail = equipment
                        }
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .move(edge: .trailing)),
                            removal: .opacity.combined(with: .move(edge: .leading))
                        ))
                }
            }
        }
        .animation(HelmAnimation.snappy, value: viewModel.selectedCategory)
        .animation(HelmAnimation.snappy, value: viewModel.searchText)
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        GlassCard(style: .subtle) {
            VStack(spacing: HelmSpacing.lg) {
                ZStack {
                    Circle()
                        .fill(HelmColors.oceanBlue.opacity(0.15))
                        .frame(width: 100, height: 100)

                    Image(systemName: "wrench.and.screwdriver")
                        .font(.system(size: 40, weight: .light))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [HelmColors.seafoam, HelmColors.oceanBlue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }

                VStack(spacing: HelmSpacing.sm) {
                    Text(String(localized: "No Equipment Yet"))
                        .font(HelmFonts.title3)
                        .foregroundStyle(HelmColors.pearl)

                    Text(String(localized: "Add your first piece of equipment to start tracking maintenance and keep your vessel in top condition."))
                        .font(HelmFonts.callout)
                        .foregroundStyle(HelmColors.moonlight.opacity(0.7))
                        .multilineTextAlignment(.center)
                }

                GlassButton(
                    String(localized: "Add Equipment"),
                    icon: "plus",
                    variant: .primary
                ) {
                    viewModel.showingAddSheet = true
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, HelmSpacing.lg)
        }
    }

    // MARK: - Floating Add Button

    private var addButton: some View {
        Button {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            viewModel.showingAddSheet = true
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(HelmColors.midnight)
                .frame(width: 60, height: 60)
                .background {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [HelmColors.seafoam, HelmColors.seafoam.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.3), Color.clear],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                }
                .shadow(color: HelmColors.seafoam.opacity(0.4), radius: 12, x: 0, y: 4)
        }
        .padding(.trailing, HelmSpacing.lg)
        .padding(.bottom, HelmSpacing.lg)
    }

    // MARK: - Helpers

    private func countForCategory(_ category: EquipmentCategory) -> Int {
        viewModel.equipment.filter { $0.category == category }.count
    }

    private func worstStatusForCategory(_ category: EquipmentCategory) -> MaintenanceStatus {
        let items = viewModel.equipment.filter { $0.category == category }
        if items.contains(where: { $0.maintenanceStatus == .overdue }) { return .overdue }
        if items.contains(where: { $0.maintenanceStatus == .dueSoon }) { return .dueSoon }
        return .ok
    }
}

// MARK: - Category Card

private struct CategoryCardView: View {

    let category: EquipmentCategory
    let count: Int
    let worstStatus: MaintenanceStatus
    let isSelected: Bool

    @State private var isHovered = false

    var body: some View {
        GlassCard(
            radius: HelmRadius.lg,
            padding: HelmSpacing.md
        ) {
            VStack(alignment: .leading, spacing: HelmSpacing.md) {
                HStack {
                    // Category icon
                    ZStack {
                        RoundedRectangle(cornerRadius: HelmRadius.md, style: .continuous)
                            .fill(iconColor.opacity(0.15))
                            .frame(width: 44, height: 44)

                        Image(systemName: category.systemImage)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(iconColor)
                    }

                    Spacer()

                    // Status dot
                    statusIndicator
                }

                VStack(alignment: .leading, spacing: HelmSpacing.xs) {
                    Text(category.displayName)
                        .font(HelmFonts.headline)
                        .foregroundStyle(HelmColors.pearl)
                        .lineLimit(1)

                    Text(String(localized: "\(count) items"))
                        .font(HelmFonts.caption)
                        .foregroundStyle(HelmColors.moonlight.opacity(0.6))
                }
            }
        }
        .overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: HelmRadius.lg, style: .continuous)
                    .strokeBorder(HelmColors.seafoam.opacity(0.6), lineWidth: 1.5)
            }
        }
        .shadow(
            color: isSelected ? HelmColors.seafoam.opacity(0.25) : Color.clear,
            radius: isSelected ? 12 : 0
        )
        .scaleEffect(isSelected ? 0.97 : 1.0)
        .animation(HelmAnimation.snappy, value: isSelected)
    }

    private var iconColor: Color {
        switch category {
        case .motor:       return HelmColors.coral
        case .electronics: return HelmColors.amber
        case .safety:      return HelmColors.seafoam
        case .hull:        return HelmColors.oceanBlue
        case .comfort:     return HelmColors.moonlight
        case .navigation:  return HelmColors.seafoam
        }
    }

    @ViewBuilder
    private var statusIndicator: some View {
        Circle()
            .fill(statusColor)
            .frame(width: 10, height: 10)
            .shadow(color: statusColor.opacity(0.6), radius: 4)
    }

    private var statusColor: Color {
        switch worstStatus {
        case .overdue:  return HelmColors.coral
        case .dueSoon:  return HelmColors.amber
        case .ok:       return HelmColors.seafoam
        }
    }
}

// MARK: - Equipment Row

private struct EquipmentRowView: View {

    let equipment: Equipment

    var body: some View {
        GlassCard(style: .subtle, padding: HelmSpacing.md) {
            HStack(spacing: HelmSpacing.md) {
                // Photo or category icon
                equipmentThumbnail

                // Info
                VStack(alignment: .leading, spacing: HelmSpacing.xs) {
                    Text(equipment.name)
                        .font(HelmFonts.headline)
                        .foregroundStyle(HelmColors.pearl)
                        .lineLimit(1)

                    HStack(spacing: HelmSpacing.sm) {
                        if let manufacturer = equipment.manufacturer, !manufacturer.isEmpty {
                            Text(manufacturer)
                                .font(HelmFonts.caption)
                                .foregroundStyle(HelmColors.moonlight.opacity(0.6))
                        }

                        Text(equipment.category.displayName)
                            .font(HelmFonts.caption)
                            .foregroundStyle(HelmColors.oceanBlue)
                    }
                }

                Spacer()

                // Status
                statusBadgeForEquipment

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(HelmColors.moonlight.opacity(0.3))
            }
        }
    }

    @ViewBuilder
    private var equipmentThumbnail: some View {
        if let data = equipment.photoData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous))
        } else {
            ZStack {
                RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous)
                    .fill(HelmColors.oceanBlue.opacity(0.2))
                    .frame(width: 44, height: 44)

                Image(systemName: equipment.category.systemImage)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(HelmColors.oceanBlue)
            }
        }
    }

    @ViewBuilder
    private var statusBadgeForEquipment: some View {
        switch equipment.maintenanceStatus {
        case .overdue:
            StatusBadge(.critical, text: String(localized: "Overdue"))
        case .dueSoon:
            StatusBadge(.warning, text: String(localized: "Due Soon"))
        case .ok:
            StatusBadge(.good, text: String(localized: "OK"))
        }
    }
}

// MARK: - Navigation Destination Helper

private extension View {
    func navigationDestination<T: Identifiable>(
        item: Binding<T?>,
        @ViewBuilder destination: @escaping (T) -> some View
    ) -> some View {
        self.navigationDestination(isPresented: Binding(
            get: { item.wrappedValue != nil },
            set: { if !$0 { item.wrappedValue = nil } }
        )) {
            if let value = item.wrappedValue {
                destination(value)
            }
        }
    }
}

// MARK: - Preview

#Preview("Equipment Grid") {
    NavigationStack {
        EquipmentGridView(
            boat: .init(name: "Sea Spirit", model: "Azimut 55", year: 2023),
            viewModel: EquipmentViewModel()
        )
    }
    .preferredColorScheme(.dark)
}
