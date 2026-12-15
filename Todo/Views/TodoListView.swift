//
//  TodoListView.swift
//  Todo
//
//  Created by Matthieu on 15/12/2026.
//

import SwiftUI
import SwiftData

/// Écran principal, direction visuelle « Bloc » : une carte par tâche,
/// un bandeau de progression et un bouton + flottant qui ouvre la saisie.
/// Les couleurs viennent de l'Asset Catalog (variantes claire et sombre).
struct TodoListView: View {
    @Bindable var viewModel: TodoListViewModel
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        List {
            header
                .cardRow(top: 0, bottom: 10)

            if viewModel.isComposing {
                composer
                    .cardRow()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }

            ForEach(viewModel.items) { item in
                TodoCard(item: item) {
                    withAnimation(.snappy) { viewModel.toggle(item) }
                }
                .cardRow()
            }
            .onDelete { offsets in
                withAnimation { viewModel.deleteItems(at: offsets) }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .contentMargins(.bottom, 96, for: .scrollContent)
        .background(Color.paper)
        .overlay {
            if viewModel.items.isEmpty && !viewModel.isComposing {
                EmptyState()
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if !viewModel.isComposing {
                addButton
            }
        }
        .onChange(of: isFieldFocused) { _, focused in
            if !focused {
                withAnimation(.snappy) { viewModel.endComposingIfEmpty() }
            }
        }
    }

    // MARK: - Morceaux de l'écran

    private var header: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("À faire")
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .foregroundStyle(Color.ink)
                .accessibilityAddTraits(.isHeader)

            if !viewModel.items.isEmpty {
                ProgressBanner(
                    done: viewModel.doneCount,
                    total: viewModel.items.count,
                    progress: viewModel.progress
                )
            }
        }
        .padding(.top, 16)
        .padding(.horizontal, 4)
    }

    private var composer: some View {
        HStack(spacing: 12) {
            TextField("Nouvelle tâche", text: $viewModel.newTitle)
                .font(.body.weight(.medium))
                .foregroundStyle(Color.ink)
                .focused($isFieldFocused)
                .submitLabel(.done)
                .onSubmit(add)
                .onAppear { isFieldFocused = true }

            Button(action: add) {
                Image(systemName: "checkmark")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.onAccent)
                    .frame(width: 44, height: 44)
                    .background(Color.accentColor, in: .rect(cornerRadius: 14))
            }
            .buttonStyle(.plain)
            .disabled(!viewModel.canAddItem)
            .opacity(viewModel.canAddItem ? 1 : 0.4)
            .accessibilityLabel("Ajouter")
        }
        .padding(.leading, 18)
        .padding(.trailing, 8)
        .frame(minHeight: 60)
        .background(Color.card, in: .rect(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(Color.accentColor, lineWidth: 2)
        }
    }

    private var addButton: some View {
        Button {
            withAnimation(.snappy) { viewModel.startComposing() }
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(Color.onAccent)
                .frame(width: 64, height: 64)
                .background(Color.accentColor, in: .rect(cornerRadius: 22))
                .shadow(color: Color.accentColor.opacity(0.35), radius: 10, y: 8)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Ajouter une tâche")
        .padding(.trailing, 20)
        .padding(.bottom, 12)
        .transition(.scale.combined(with: .opacity))
    }

    private func add() {
        guard viewModel.canAddItem else {
            // Valider un champ vide referme la saisie.
            isFieldFocused = false
            return
        }
        withAnimation(.snappy) { viewModel.addItem() }
        // On garde le clavier ouvert pour enchaîner plusieurs tâches.
        isFieldFocused = true
    }
}

// MARK: - Composants

private struct ProgressBanner: View {
    let done: Int
    let total: Int
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(done) sur \(total)")
                    .font(.system(.title, design: .rounded, weight: .bold))
                    .foregroundStyle(Color.bannerText)
                Spacer()
                Text(done > 1 ? "terminées" : "terminée")
                    .font(.subheadline)
                    .foregroundStyle(Color.bannerMuted)
            }

            Capsule()
                .fill(Color.progressTrack)
                .frame(height: 8)
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule()
                            .fill(Color.accentColor)
                            .frame(width: proxy.size.width * progress)
                    }
                }
                .animation(.snappy, value: progress)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .background(Color.banner, in: .rect(cornerRadius: 22))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(done) tâches terminées sur \(total)")
    }
}

private struct TodoCard: View {
    let item: TodoItem
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 12) {
                CheckBox(isOn: item.isDone)
                    .frame(width: 44, height: 44)
                Text(item.title)
                    .font(.body.weight(item.isDone ? .regular : .medium))
                    .strikethrough(item.isDone)
                    .foregroundStyle(item.isDone ? Color.inkMuted : Color.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(.leading, 8)
            .padding(.trailing, 16)
            .padding(.vertical, 8)
            .frame(minHeight: 60)
            .background(item.isDone ? Color.cardDone : Color.card, in: .rect(cornerRadius: 18))
            .shadow(color: .black.opacity(item.isDone ? 0 : 0.06), radius: 3, y: 1)
            .contentShape(.rect(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .accessibilityValue(item.isDone ? "Terminée" : "À faire")
    }
}

private struct CheckBox: View {
    let isOn: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(Color.checkboxBorder, lineWidth: 2)
                .opacity(isOn ? 0 : 1)
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.accentColor)
                .opacity(isOn ? 1 : 0)
            Image(systemName: "checkmark")
                .font(.system(size: 13, weight: .heavy))
                .foregroundStyle(Color.onAccent)
                .scaleEffect(isOn ? 1 : 0.4)
                .opacity(isOn ? 1 : 0)
        }
        .frame(width: 26, height: 26)
        .accessibilityHidden(true)
    }
}

private struct EmptyState: View {
    var body: some View {
        VStack(spacing: 10) {
            illustration
                .padding(.bottom, 12)
            Text("Table rase")
                .font(.system(.title2, design: .rounded, weight: .bold))
                .foregroundStyle(Color.ink)
            Text("Touche + pour noter ta première tâche.")
                .font(.subheadline)
                .foregroundStyle(Color.inkMuted)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 48)
        .accessibilityElement(children: .combine)
    }

    private var illustration: some View {
        VStack(spacing: 6) {
            ForEach(0..<2, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.cardDone)
                    .frame(width: 92, height: 22)
            }
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(Color.accentColor, style: StrokeStyle(lineWidth: 2, dash: [5, 4]))
                .frame(width: 92, height: 22)
                .overlay {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.accentColor)
                }
        }
        .accessibilityHidden(true)
    }
}

private extension View {
    /// Ligne de liste sans fond ni séparateur, pour poser une carte sur le fond de l'écran.
    func cardRow(top: CGFloat = 5, bottom: CGFloat = 5) -> some View {
        listRowInsets(EdgeInsets(top: top, leading: 16, bottom: bottom, trailing: 16))
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
    }
}

#Preview("Avec des tâches") {
    let container = try! ModelContainer(
        for: TodoItem.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let context = container.mainContext
    context.insert(TodoItem(title: "Rendre le livre à la bibliothèque", isDone: true))
    context.insert(TodoItem(title: "Réserver le train pour Lyon", isDone: true))
    context.insert(TodoItem(title: "Payer la facture d'électricité"))
    context.insert(TodoItem(title: "Appeler le plombier"))
    context.insert(TodoItem(title: "Acheter du pain"))
    return TodoListView(viewModel: TodoListViewModel(modelContext: context))
        .modelContainer(container)
}

#Preview("Liste vide") {
    let container = try! ModelContainer(
        for: TodoItem.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    TodoListView(viewModel: TodoListViewModel(modelContext: container.mainContext))
        .modelContainer(container)
}
