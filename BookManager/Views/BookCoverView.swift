import SwiftUI

struct BookCoverView: View {

    // Посилання на обкладинки
    let imageLinks: ImageLinks?

    // Розміри зображення
    let width: CGFloat
    let height: CGFloat

    // Отримання адреси обкладинки
    private var imageURL: URL? {

        let link = imageLinks?.large
            ?? imageLinks?.medium
            ?? imageLinks?.thumbnail
            ?? imageLinks?.smallThumbnail

        guard let link = link else {
            return nil
        }

        // Перетворення HTTP на HTTPS
        let secureLink = link.replacingOccurrences(
            of: "http://",
            with: "https://"
        )

        return URL(string: secureLink)
    }

    var body: some View {

        Group {

            if let url = imageURL {

                AsyncImage(url: url) { phase in

                    switch phase {

                    // Зображення завантажується
                    case .empty:

                        ProgressView()

                    // Успішне завантаження
                    case .success(let image):

                        image
                            .resizable()
                            .scaledToFit()

                    // Помилка завантаження
                    case .failure:

                        placeholder

                    @unknown default:

                        placeholder
                    }
                }

            } else {

                placeholder
            }
        }
        .frame(width: width, height: height)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }

    // Зображення за відсутності обкладинки
    private var placeholder: some View {

        Image(systemName: "book.closed")
            .resizable()
            .scaledToFit()
            .foregroundStyle(.gray)
            .padding(15)
    }
}
