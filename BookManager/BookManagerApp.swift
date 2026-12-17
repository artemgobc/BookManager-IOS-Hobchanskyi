import SwiftUI

@main
struct BookManagerApp: App {

    // Спільне сховище книг
    @StateObject private var readingList =
        ReadingListService()

    var body: some Scene {

        WindowGroup {

            ContentView()
                .environmentObject(readingList)
        }
    }
}
