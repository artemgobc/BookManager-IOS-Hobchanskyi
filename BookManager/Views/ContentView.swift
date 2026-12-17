import SwiftUI

struct ContentView: View {

    @EnvironmentObject var readingList: ReadingListService

    var body: some View {

        TabView {

            // Перша вкладка - пошук
            SearchView()
                .tabItem {

                    Label(
                        "Пошук",
                        systemImage: "magnifyingglass"
                    )
                }

            // Друга вкладка - збережені книги
            ReadingListView()
                .tabItem {

                    Label(
                        "Список для читання",
                        systemImage: "bookmark.fill"
                    )
                }
        }

        // Відображення помилок локального сховища
        .alert(
            "Помилка",
            isPresented: Binding(
                get: {
                    readingList.errorMessage != nil
                },
                set: { value in
                    if !value {
                        readingList.errorMessage = nil
                    }
                }
            )
        ) {

            Button("OK", role: .cancel) { }

        } message: {

            Text(readingList.errorMessage ?? "")
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(ReadingListService())
}
