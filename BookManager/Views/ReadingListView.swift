import SwiftUI
import UIKit

struct ReadingListView: View {

    // Доступ до збережених книг
    @EnvironmentObject var readingList: ReadingListService

    var body: some View {

        NavigationStack {

            Group {

                // Якщо список порожній
                if readingList.savedBooks.isEmpty {

                    VStack(spacing: 15) {

                        Image(systemName: "bookmark")
                            .font(.system(size: 60))
                            .foregroundStyle(.gray)

                        Text("Список порожній")
                            .font(.title2)
                            .bold()

                        Text("Додайте книги зі сторінки пошуку")
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()

                } else {

                    // Список збережених книг
                    List {

                        ForEach(readingList.savedBooks) { savedBook in

                            NavigationLink {

                                BookDetailView(
                                    book: savedBook.book
                                )

                            } label: {

                                HStack(spacing: 15) {

                                    // Локально збережена обкладинка
                                    if let data = savedBook.coverData,
                                       let image = UIImage(data: data) {

                                        Image(uiImage: image)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(
                                                width: 70,
                                                height: 100
                                            )
                                            .cornerRadius(8)

                                    } else {

                                        Image(systemName: "book.closed")
                                            .font(.largeTitle)
                                            .foregroundStyle(.gray)
                                            .frame(
                                                width: 70,
                                                height: 100
                                            )
                                    }

                                    // Інформація про книгу
                                    VStack(
                                        alignment: .leading,
                                        spacing: 8
                                    ) {

                                        Text(
                                            savedBook.book.volumeInfo.title
                                            ?? "Без назви"
                                        )
                                        .font(.headline)
                                        .lineLimit(2)

                                        Text(
                                            savedBook.book.volumeInfo.authors?
                                                .joined(separator: ", ")
                                            ?? "Автор невідомий"
                                        )
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                    }
                                }
                                .padding(.vertical, 5)
                            }

                            // Видалення свайпом
                            .swipeActions {

                                Button(role: .destructive) {

                                    readingList.removeBook(
                                        savedBook.book
                                    )

                                } label: {

                                    Label(
                                        "Видалити",
                                        systemImage: "trash"
                                    )
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Список для читання")
        }
    }
    
    
}

#Preview {
    ReadingListView()
        .environmentObject(ReadingListService())
}
