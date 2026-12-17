import Foundation
import Combine

@MainActor
class BookSearchViewModel: ObservableObject {

    // Текст пошуку
    @Published var searchText = ""

    // Тип пошуку
    @Published var searchByAuthor = false

    // Масив знайдених книг
    @Published var books: [Book] = []

    // Стан завантаження
    @Published var isLoading = false

    // Повідомлення про помилку
    @Published var errorMessage: String?

    // Наявність наступних результатів
    @Published var hasMore = false

    // Сервіс для роботи з API
    private let bookService = BookService()

    // Початкова позиція пошуку
    private var startIndex = 0

    // Кількість книг на одній сторінці
    private let pageSize = 10

    // Поточний запит
    private var currentQuery = ""

    // Початок нового пошуку
    func searchBooks() async {

        guard !isLoading else { return }

        let text = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !text.isEmpty else {
            errorMessage = "Введіть назву книги або автора"
            return
        }

        // Очищення попередніх результатів
        books = []
        startIndex = 0
        errorMessage = nil
        hasMore = true

        // Формування типу пошуку
        if searchByAuthor {
            currentQuery = "inauthor:\"\(text)\""
        } else {
            currentQuery = "intitle:\"\(text)\""
        }

        await loadMoreBooks()
    }

    // Завантаження наступної сторінки
    func loadMoreBooks() async {

        guard !isLoading && hasMore else {
            return
        }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {

            let response = try await bookService.searchBooks(
                query: currentQuery,
                startIndex: startIndex,
                maxResults: pageSize
            )

            let newBooks = response.items ?? []

            // Додавання книг без повторів
            for book in newBooks {

                if !books.contains(where: { $0.id == book.id }) {
                    books.append(book)
                }
            }

            // Перехід до наступної сторінки
            startIndex += newBooks.count

            // Перевірка наявності наступних книг
            hasMore = !newBooks.isEmpty &&
                      startIndex < response.totalItems

            if books.isEmpty {
                errorMessage = "Книг не знайдено"
            }

        } catch {

            errorMessage = error.localizedDescription
        }
    }
}
