import SwiftUI

struct SearchView: View {

    @StateObject private var viewModel =
        BookSearchViewModel()

    @State private var showResults = false

    var body: some View {

        NavigationStack {

            VStack(spacing: 25) {

                Spacer()

                Image(systemName: "books.vertical.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.blue)

                Text("Менеджер книг")
                    .font(.largeTitle)
                    .bold()

                // Вибір типу пошуку
                Picker("Тип пошуку",
                       selection: $viewModel.searchByAuthor) {

                    Text("За назвою")
                        .tag(false)

                    Text("За автором")
                        .tag(true)
                }
                .pickerStyle(.segmented)

                // Поле введення
                TextField(
                    viewModel.searchByAuthor
                    ? "Введіть ім'я автора"
                    : "Введіть назву книги",
                    text: $viewModel.searchText
                )
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()

                // Кнопка пошуку
                Button {

                    showResults = true

                } label: {

                    Label(
                        "Знайти книги",
                        systemImage: "magnifyingglass"
                    )
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundStyle(.white)
                    .cornerRadius(12)
                }
                .disabled(
                    viewModel.searchText
                        .trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                )

                Spacer()
            }
            .padding(25)

            .navigationDestination(
                isPresented: $showResults
            ) {
                SearchResultsView(viewModel: viewModel)
            }
        }
    }
}

#Preview {
    SearchView()
        .environmentObject(ReadingListService())
}
