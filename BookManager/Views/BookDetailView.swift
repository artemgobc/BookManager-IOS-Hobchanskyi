import SwiftUI
import UIKit

struct BookDetailView: View {

    // Вибрана книга
    let book: Book

    // Доступ до локального сховища
    @EnvironmentObject var readingList: ReadingListService

    var body: some View {

        ScrollView {

            VStack(spacing: 20) {

                // Перевірка локально збереженої обкладинки
                if let savedBook =
                    readingList.getSavedBook(book),
                   let data = savedBook.coverData,
                   let image = UIImage(data: data) {

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 300)
                        .cornerRadius(8)
                        .shadow(radius: 5)

                } else {

                    // Завантаження обкладинки з інтернету
                    BookCoverView(
                        imageLinks: book.volumeInfo.imageLinks,
                        width: 200,
                        height: 300
                    )
                    .shadow(radius: 5)
                }

                // Назва
                Text(book.volumeInfo.title ?? "Без назви")
                    .font(.title)
                    .bold()
                    .multilineTextAlignment(.center)

                // Автори
                Text(
                    book.volumeInfo.authors?
                        .joined(separator: ", ")
                    ?? "Автор невідомий"
                )
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

                // Рейтинг
                HStack(spacing: 8) {

                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)

                    if let rating =
                        book.volumeInfo.averageRating {

                        Text(
                            String(format: "%.1f / 5", rating)
                        )
                        .font(.headline)

                    } else {

                        Text("Немає оцінок")
                            .foregroundStyle(.secondary)
                    }
                }

                // Перевірка наявності книги у списку
                if readingList.isSaved(book) {

                    // Кнопка видалення
                    Button {

                        readingList.removeBook(book)

                    } label: {

                        Label(
                            "Видалити зі списку",
                            systemImage: "bookmark.slash"
                        )
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .foregroundStyle(.white)
                        .cornerRadius(12)
                    }

                } else {

                    // Кнопка додавання
                    Button {

                        Task {
                            await readingList.addBook(book)
                        }

                    } label: {

                        HStack {

                            if readingList.isSaving {

                                ProgressView()
                                    .tint(.white)

                                Text("Збереження...")

                            } else {

                                Label(
                                    "Додати до списку",
                                    systemImage: "bookmark"
                                )
                            }
                        }
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundStyle(.white)
                        .cornerRadius(12)
                    }
                    .disabled(readingList.isSaving)
                }
                
                // Фотонотатки лише для збережених книг
                if readingList.isSaved(book) {

                    Divider()

                    PhotoNoteView(book: book)
                }

                Divider()

                // Опис книги
                VStack(alignment: .leading, spacing: 12) {

                    Text("Анотація")
                        .font(.title2)
                        .bold()

                    Text(
                        book.volumeInfo.description
                        ?? "Опис книги відсутній"
                    )
                    .font(.body)
                    .lineSpacing(5)
                    .fixedSize(
                        horizontal: false,
                        vertical: true
                    )
                }
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
            }
            .padding(20)
        }
        .navigationTitle("Інформація про книгу")
        .navigationBarTitleDisplayMode(.inline)
    }
}
