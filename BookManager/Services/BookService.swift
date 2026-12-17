import Foundation

class BookService {

    // Адреса Google Books API
    private let baseURL =
        "https://www.googleapis.com/books/v1/volumes"

    // Отримання API-ключа
    private let apiKey =
        ProcessInfo.processInfo.environment["BOOKS_API_KEY"] ?? ""

    // Пошук книг
    func searchBooks(
        query: String,
        startIndex: Int,
        maxResults: Int = 10
    ) async throws -> BooksResponse {

        // Перевірка наявності ключа
        guard !apiKey.isEmpty else {
            throw NSError(
                domain: "BookService",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Не знайдено API-ключ"
                ]
            )
        }

        // Формування адреси запиту
        var components = URLComponents(string: baseURL)

        // Параметри запиту
        components?.queryItems = [

            URLQueryItem(
                name: "q",
                value: query
            ),

            URLQueryItem(
                name: "startIndex",
                value: String(startIndex)
            ),

            URLQueryItem(
                name: "maxResults",
                value: String(maxResults)
            ),

            URLQueryItem(
                name: "printType",
                value: "books"
            )
        ]

        // Перевірка адреси
        guard let url = components?.url else {
            throw URLError(.badURL)
        }

        // Створення запиту
        var request = URLRequest(url: url)

        // Передача API-ключа
        request.setValue(
            apiKey.trimmingCharacters(in: .whitespacesAndNewlines),
            forHTTPHeaderField: "X-Goog-Api-Key"
        )

        // Передача Bundle Identifier
        request.setValue(
            Bundle.main.bundleIdentifier,
            forHTTPHeaderField: "X-Ios-Bundle-Identifier"
        )

        // Відправлення запиту
        let (data, response) =
            try await URLSession.shared.data(for: request)

        // Перевірка відповіді сервера
        guard let httpResponse =
                response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard httpResponse.statusCode == 200 else {
            print("Код помилки:", httpResponse.statusCode)
            print("Відповідь Google:", String(decoding: data, as: UTF8.self))

            throw NSError(
                domain: "BookService",
                code: httpResponse.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Помилка сервера: \(httpResponse.statusCode)"
                ]
            )
        }
        
        

        // Перетворення JSON у структури Swift
        let result = try JSONDecoder().decode(
            BooksResponse.self,
            from: data
        )

        return result
    }
}
