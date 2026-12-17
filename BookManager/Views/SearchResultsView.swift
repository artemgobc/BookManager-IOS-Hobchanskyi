import SwiftUI

struct SearchResultsView: View {

    // Отримуємо ViewModel з головного екрана
    @ObservedObject var viewModel: BookSearchViewModel

    // Контроль першого завантаження
    @State private var hasSearched = false

    var body: some View {

        VStack {

            // Завантаження перших результатів
            if viewModel.isLoading &&
                viewModel.books.isEmpty {

                ProgressView("Пошук книг...")
            }

            // Повідомлення про помилку
            else if let error = viewModel.errorMessage,
                    viewModel.books.isEmpty {

                VStack(spacing: 15) {

                    Image(systemName: "exclamationmark.circle")
                        .font(.largeTitle)
                        .foregroundStyle(.red)

                    Text(error)
                        .multilineTextAlignment(.center)

                    Button("Спробувати ще раз") {

                        Task {
                            await viewModel.searchBooks()
                        }
                    }
                }
                .padding()
            }

            // Список знайдених книг
            else {

                List {

                    ForEach(viewModel.books) { book in

                        NavigationLink {

                            BookDetailView(book: book)

                        } label: {

                            HStack(spacing: 15) {

                                // Обкладинка книги
                                BookCoverView(
                                    imageLinks: book.volumeInfo.imageLinks,
                                    width: 70,
                                    height: 100
                                )

                                VStack(
                                    alignment: .leading,
                                    spacing: 8
                                ) {

                                    // Назва книги
                                    Text(
                                        book.volumeInfo.title
                                        ?? "Без назви"
                                    )
                                    .font(.headline)
                                    .lineLimit(2)

                                    // Автори
                                    Text(
                                        book.volumeInfo.authors?
                                            .joined(separator: ", ")
                                        ?? "Автор невідомий"
                                    )
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)

                                    // Рейтинг
                                    HStack {

                                        Image(systemName: "star.fill")
                                            .foregroundStyle(.yellow)

                                        if let rating =
                                            book.volumeInfo.averageRating {

                                            Text(
                                                String(
                                                    format: "%.1f",
                                                    rating
                                                )
                                            )

                                        } else {

                                            Text("Немає оцінок")
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    .font(.caption)
                                }
                            }
                            .padding(.vertical, 5)
                        }
                    }

                    // Помилка завантаження наступної сторінки
                    if let error = viewModel.errorMessage {

                        Text(error)
                            .foregroundStyle(.red)
                    }

                    // Індикатор завантаження
                    if viewModel.isLoading {

                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                    }

                    // Пагінація
                    else if viewModel.hasMore {

                        Button {

                            Task {
                                await viewModel.loadMoreBooks()
                            }

                        } label: {

                            HStack {

                                Spacer()

                                Text("Завантажити ще")

                                Spacer()
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Результати пошуку")
        .navigationBarTitleDisplayMode(.inline)

        // Виконання пошуку при відкритті екрана
        .task {

            if !hasSearched {

                hasSearched = true

                await viewModel.searchBooks()
            }
        }
    }
}
