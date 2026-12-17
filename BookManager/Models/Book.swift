import Foundation

// Відповідь від Google Books API
struct BooksResponse: Codable {
    let totalItems: Int
    let items: [Book]?
}

// Окрема книга
struct Book: Codable, Identifiable {
    let id: String
    let volumeInfo: VolumeInfo
}

// Інформація про книгу
struct VolumeInfo: Codable {
    let title: String?
    let authors: [String]?
    let description: String?
    let averageRating: Double?
    let imageLinks: ImageLinks?
}

// Посилання на обкладинки книги
struct ImageLinks: Codable {
    let smallThumbnail: String?
    let thumbnail: String?
    let medium: String?
    let large: String?
}
