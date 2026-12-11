import SwiftUI

/// Log a saved meal (with a portion multiplier), a library food by grams, or typed-in numbers.
/// New foods and meals are built on the Mac with the coach; the phone only reads the library.
struct LogSheet: View {
    @ObservedObject var store: FoodStore
    @Environment(\.dismiss) private var dismiss

    enum Mode: String, CaseIterable { case meal = "Meal", food = "Food", quick = "Quick" }

    @State private var mode: Mode = .meal
    @State private var mealID = ""
    @State private var scale = 1.0
    @State private var foodID = ""
    @State private var grams: Double?
    @State private var quickName = ""
    @State private var kcal: Double?
    @State private var protein: Double?
    @State private var carbs: Double?
    @State private var fat: Double?
    @State private var label = ""
    @State private var time = Date()
    @State private var basis = "estimated"
    @State private var saving = false

    private static let bases = ["weighed", "label", "estimated", "photo"]

    var body: some View {
        NavigationStack {
            Form {
                Picker("Kind", selection: $mode) {
                    ForEach(Mode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)

                switch mode {
                case .meal: mealSection
                case .food: foodSection
                case .quick: quickSection
                }

                Section {
                    TextField(defaultLabel.isEmpty ? "Label" : defaultLabel, text: $label)
                    DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                    Picker("Basis", selection: $basis) {
                        ForEach(Self.bases, id: \.self) { Text($0).tag($0) }
                    }
                }

                if let preview {
                    Section("Adds") {
                        Text("\(whole(preview.kcal)) kcal · P \(whole(preview.protein)) g · C \(whole(preview.carbs)) g · F \(whole(preview.fat)) g")
                            .monospacedDigit()
                    }
                }
            }
            .navigationTitle("Log food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }.disabled(preview == nil || saving)
                }
            }
            .onAppear {
                mealID = sortedMeals.first?.id ?? ""
                foodID = sortedFoods.first?.id ?? ""
            }
        }
    }

    private var sortedMeals: [(id: String, meal: Meal)] {
        store.library.meals.map { ($0.key, $0.value) }.sorted { $0.meal.name < $1.meal.name }
    }

    private var sortedFoods: [(id: String, food: Food)] {
        store.library.foods.filter { $0.value.per100g != nil }
            .map { ($0.key, $0.value) }.sorted { $0.food.name < $1.food.name }
    }

    private var mealSection: some View {
        Section {
            if sortedMeals.isEmpty {
                Text("No saved meals yet. Build one with the coach on the Mac.").foregroundStyle(.secondary)
            } else {
                Picker("Meal", selection: $mealID) {
                    ForEach(sortedMeals, id: \.id) { Text($0.meal.name).tag($0.id) }
                }
                Stepper(value: $scale, in: 0.25...3, step: 0.25) {
                    Text("Portion × \(scale.formatted(.number.precision(.fractionLength(0...2))))")
                }
            }
        }
    }

    private var foodSection: some View {
        Section {
            Picker("Food", selection: $foodID) {
                ForEach(sortedFoods, id: \.id) { Text($0.food.name).tag($0.id) }
            }
            HStack {
                TextField("Grams", value: $grams, format: .number).keyboardType(.decimalPad)
                if let serving = store.library.foods[foodID]?.servingG {
                    Button("1 serving") { grams = serving }.buttonStyle(.borderless)
                }
            }
        }
    }

    private var quickSection: some View {
        Section {
            TextField("What", text: $quickName)
            number("kcal", $kcal)
            number("Protein g", $protein)
            number("Carbs g", $carbs)
            number("Fat g", $fat)
        }
    }

    private func number(_ title: String, _ value: Binding<Double?>) -> some View {
        TextField(title, value: value, format: .number).keyboardType(.decimalPad)
    }

    private var defaultLabel: String {
        switch mode {
        case .meal: store.library.meals[mealID]?.name ?? ""
        case .food: store.library.foods[foodID]?.name ?? ""
        case .quick: quickName
        }
    }

    /// The entry this form would save, or nil while it is incomplete.
    private var draft: (items: [ItemRef]?, adhoc: [AdhocRow]?, scale: Double?, meal: String?)? {
        switch mode {
        case .meal:
            guard let meal = store.library.meals[mealID] else { return nil }
            return (meal.items, nil, scale == 1 ? nil : scale, mealID)
        case .food:
            guard store.library.foods[foodID] != nil, let grams, grams > 0 else { return nil }
            return ([ItemRef(food: foodID, g: grams)], nil, nil, nil)
        case .quick:
            guard !quickName.isEmpty, let kcal, let protein, let carbs, let fat else { return nil }
            return (nil, [AdhocRow(name: quickName, kcal: kcal, proteinG: protein, carbsG: carbs, fatG: fat)], nil, nil)
        }
    }

    private var preview: Nutrients? {
        guard let draft else { return nil }
        let entry = FoodEntry(id: "", date: "", time: "", label: "", basis: basis, items: draft.items,
                              adhoc: draft.adhoc, scale: draft.scale)
        return entry.nutrients(in: store.library)
    }

    private func save() {
        guard let draft else { return }
        saving = true
        let finalLabel = label.isEmpty ? defaultLabel : label
        Task {
            await store.add(label: finalLabel, time: time, basis: basis, meal: draft.meal, habit: nil,
                            items: draft.items, adhoc: draft.adhoc, scale: draft.scale)
            dismiss()
        }
    }
}

private func whole(_ value: Double) -> String {
    value.formatted(.number.precision(.fractionLength(0)))
}
