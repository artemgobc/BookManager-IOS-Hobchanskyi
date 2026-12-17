import Foundation

struct SavedBook: Codable, Identifiable {

    // Інформація про книгу
    let book: Book

    // Збережена обкладинка
    let coverData: Data?

    // Фотографія-нотатка
    var noteData: Data?

    // Унікальний ідентифікатор
    var id: String {
        book.id
    }
}
