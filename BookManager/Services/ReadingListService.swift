import Foundation
import Combine
import UIKit

@MainActor
class ReadingListService: ObservableObject {

    // Масив збережених книг
    @Published private(set) var savedBooks: [SavedBook] = []

    // Повідомлення про помилки
    @Published var errorMessage: String?

    // Стан збереження
    @Published private(set) var isSaving = false

    // Шлях до локального файлу
    private let fileURL = FileManager.default
        .urls(for: .documentDirectory,
              in: .userDomainMask)[0]
        .appendingPathComponent("readingList.json")

    private var loadFailed = false

    // Завантаження книг при запуску
    init() {
        loadBooks()
    }

    // Перевірка наявності книги у списку
    func isSaved(_ book: Book) -> Bool {

        savedBooks.contains {
            $0.id == book.id
        }
    }

    // Отримання збереженої книги
    func getSavedBook(_ book: Book) -> SavedBook? {

        savedBooks.first {
            $0.id == book.id
        }
    }

    // Додавання книги
    func addBook(_ book: Book) async {

        guard !isSaved(book), !isSaving else {
            return
        }

        isSaving = true

        defer {
            isSaving = false
        }

        var coverData: Data?

        // Отримання посилання на обкладинку
        let links = book.volumeInfo.imageLinks

        let link = links?.large
            ?? links?.medium
            ?? links?.thumbnail
            ?? links?.smallThumbnail

        // Завантаження обкладинки
        if let link = link {

            let secureLink = link.replacingOccurrences(
                of: "http://",
                with: "https://"
            )

            guard let url = URL(string: secureLink) else {
                errorMessage = "Некоректне посилання на обкладинку"
                return
            }

            do {

                let (data, _) =
                    try await URLSession.shared.data(from: url)

                guard let image = UIImage(data: data),
                      let jpeg = image.jpegData(
                        compressionQuality: 0.85
                      ) else {

                    errorMessage = "Не вдалося отримати обкладинку"
                    return
                }

                coverData = jpeg

            } catch {

                errorMessage = "Помилка завантаження обкладинки"
                return
            }
        }

        // Створення збереженої книги
        let savedBook = SavedBook(
            book: book,
            coverData: coverData,
            noteData: nil
        )

        // Додавання до списку
        var updatedBooks = savedBooks

        updatedBooks.append(savedBook)

        saveBooks(updatedBooks)
    }

    // Видалення книги
    func removeBook(_ book: Book) {

        let updatedBooks = savedBooks.filter {
            $0.id != book.id
        }

        saveBooks(updatedBooks)
    }

    // Збереження інформації у файл
    private func saveBooks(_ books: [SavedBook]) {

        guard !loadFailed else {
            errorMessage = "Файл списку недоступний"
            return
        }

        do {

            let data = try JSONEncoder().encode(books)

            try data.write(
                to: fileURL,
                options: .atomic
            )

            savedBooks = books

        } catch {

            errorMessage = "Помилка збереження книг"
        }
    }

    // Читання інформації з файлу
    private func loadBooks() {

        guard FileManager.default.fileExists(
            atPath: fileURL.path
        ) else {
            return
        }

        do {

            let data = try Data(contentsOf: fileURL)

            savedBooks = try JSONDecoder().decode(
                [SavedBook].self,
                from: data
            )

        } catch {

            loadFailed = true
            errorMessage = "Помилка завантаження збережених книг"
        }
    }
    
    // Збереження фотографії-нотатки
    func savePhotoNote(_ image: UIImage, for book: Book) {

        // Пошук книги у списку
        guard let index = savedBooks.firstIndex(
            where: { $0.id == book.id }
        ) else {

            errorMessage = "Книга відсутня у списку"
            return
        }

        // Зменшення розміру фотографії
        let maxSize: CGFloat = 1200

        let ratio = min(
            1,
            maxSize / max(image.size.width, image.size.height)
        )

        let newSize = CGSize(
            width: image.size.width * ratio,
            height: image.size.height * ratio
        )

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1

        let renderer = UIGraphicsImageRenderer(
            size: newSize,
            format: format
        )

        let resizedImage = renderer.image { _ in

            image.draw(
                in: CGRect(
                    origin: .zero,
                    size: newSize
                )
            )
        }

        // Перетворення фотографії у JPEG
        guard let imageData = resizedImage.jpegData(
            compressionQuality: 0.8
        ) else {

            errorMessage = "Помилка обробки фотографії"
            return
        }

        // Збереження фотографії до конкретної книги
        var updatedBooks = savedBooks

        updatedBooks[index].noteData = imageData

        saveBooks(updatedBooks)
    }

    // Видалення фотографії-нотатки
    func deletePhotoNote(for book: Book) {

        guard let index = savedBooks.firstIndex(
            where: { $0.id == book.id }
        ) else {
            return
        }

        var updatedBooks = savedBooks

        updatedBooks[index].noteData = nil

        saveBooks(updatedBooks)
    }
}
