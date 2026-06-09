import SwiftUI

struct AssetsView: View {
    @EnvironmentObject private var store: MOAStore
    @State private var showingAddAsset = false
    @State private var selectedOwner: OwnerType?

    private var visibleAssets: [Asset] {
        store.assets
            .filter { !$0.isArchived }
            .filter { asset in
                guard let selectedOwner else {
                    return true
                }
                return asset.owner == selectedOwner
            }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ownerFilter

                    ForEach(visibleAssets) { asset in
                        AssetRow(asset: asset) {
                            store.archive(asset)
                        }
                    }
                }
                .padding(18)
            }
            .background(Color.moaBackground.ignoresSafeArea())
            .navigationTitle("Assets")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddAsset = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddAsset) {
                AddAssetView { asset in
                    store.addAsset(asset)
                }
            }
        }
    }

    private var ownerFilter: some View {
        HStack(spacing: 8) {
            FilterChip(title: "전체", isSelected: selectedOwner == nil) {
                selectedOwner = nil
            }

            ForEach(OwnerType.allCases) { owner in
                FilterChip(title: owner.displayName, isSelected: selectedOwner == owner) {
                    selectedOwner = owner
                }
            }

            Spacer(minLength: 0)
        }
    }
}

private struct AssetRow: View {
    let asset: Asset
    let onArchive: () -> Void

    var body: some View {
        GlassCard(cornerRadius: 22) {
            HStack(spacing: 14) {
                Image(systemName: asset.type.systemImageName)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(asset.isLiability ? .red : .moaAccent)
                    .frame(width: 42, height: 42)
                    .background(.white.opacity(0.65), in: Circle())

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text(asset.name)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(Color.moaInk)

                        Text(asset.owner.displayName)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.black.opacity(0.05), in: Capsule())
                    }

                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    Text(MOAFormatters.krw(asset.currentValueKRW))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(asset.isLiability ? .red : .moaInk)

                    Button(role: .destructive, action: onArchive) {
                        Image(systemName: "archivebox")
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var subtitle: String {
        if let symbol = asset.symbol, let market = asset.market {
            return "\(asset.type.displayName) · \(market) \(symbol)"
        }

        return asset.type.displayName
    }
}

private struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? .white : .moaInk)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(isSelected ? Color.moaAccent : Color.white.opacity(0.72), in: Capsule())
        }
    }
}

private struct AddAssetView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var selectedType: AssetType = .cash
    @State private var selectedOwner: OwnerType = .joint
    @State private var value = ""
    @State private var memo = ""

    let onSave: (Asset) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("기본 정보") {
                    TextField("자산 이름", text: $name)

                    Picker("유형", selection: $selectedType) {
                        ForEach(AssetType.allCases) { type in
                            Text(type.displayName).tag(type)
                        }
                    }

                    Picker("소유자", selection: $selectedOwner) {
                        ForEach(OwnerType.allCases) { owner in
                            Text(owner.displayName).tag(owner)
                        }
                    }
                }

                Section("금액") {
                    TextField("KRW 금액", text: $value)
                        .keyboardType(.numberPad)
                }

                Section("메모") {
                    TextField("선택 사항", text: $memo, axis: .vertical)
                        .lineLimit(3, reservesSpace: true)
                }
            }
            .navigationTitle("자산 추가")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") {
                        save()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || decimalValue == nil)
                }
            }
        }
    }

    private var decimalValue: Decimal? {
        Decimal(string: value.filter { $0.isNumber })
    }

    private func save() {
        guard let decimalValue else {
            return
        }

        let asset = Asset(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            type: selectedType,
            owner: selectedOwner,
            manualValue: decimalValue,
            currentValueKRW: decimalValue,
            memo: memo
        )

        onSave(asset)
        dismiss()
    }
}

#Preview {
    AssetsView()
        .environmentObject(MOAStore())
}
