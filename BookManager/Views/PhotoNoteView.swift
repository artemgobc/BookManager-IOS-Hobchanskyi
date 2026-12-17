import SwiftUI
import UIKit
import AVFoundation
import PhotosUI

struct PhotoNoteView: View {

    // Поточна книга
    let book: Book

    // Локальне сховище
    @EnvironmentObject var readingList: ReadingListService

    // Стан відкриття камери
    @State private var showCamera = false

    // Вибрана фотографія з галереї
    @State private var selectedPhoto: PhotosPickerItem?

    // Повідомлення про помилку камери
    @State private var showCameraError = false

    @State private var cameraErrorMessage = ""

    var body: some View {

        VStack(spacing: 15) {

            // Заголовок
            Text("Фотонотатка")
                .font(.title2)
                .bold()
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )

            // Відображення збереженої фотографії
            if let savedBook = readingList.getSavedBook(book),
               let data = savedBook.noteData,
               let image = UIImage(data: data) {

                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .cornerRadius(12)

                // Видалення фотографії
                Button(role: .destructive) {

                    readingList.deletePhotoNote(for: book)

                } label: {

                    Label(
                        "Видалити фотонотаток",
                        systemImage: "trash"
                    )
                }

            } else {

                Text("Фотонотатка відсутня")
                    .foregroundStyle(.secondary)
            }

            // Відкриття камери
            Button {

                Task {
                    await openCamera()
                }

            } label: {

                Label(
                    "Зробити фотонотаток",
                    systemImage: "camera.fill"
                )
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundStyle(.white)
                .cornerRadius(12)
            }

            // Вибір фотографії для тестування у симуляторі
            #if targetEnvironment(simulator)

            PhotosPicker(
                selection: $selectedPhoto,
                matching: .images
            ) {

                Label(
                    "Вибрати фото з галереї",
                    systemImage: "photo"
                )
            }

            #endif
        }

        // Відкриття камери на весь екран
        .fullScreenCover(isPresented: $showCamera) {

            CameraView { image in

                readingList.savePhotoNote(
                    image,
                    for: book
                )
            }
            .ignoresSafeArea()
        }

        // Обробка вибраної фотографії
        .task(id: selectedPhoto) {

            guard let item = selectedPhoto else {
                return
            }

            do {

                if let data = try await item.loadTransferable(
                    type: Data.self
                ),

                   let image = UIImage(data: data) {

                    readingList.savePhotoNote(
                        image,
                        for: book
                    )

                } else {

                    readingList.errorMessage =
                        "Не вдалося відкрити фотографію"
                }

            } catch {

                readingList.errorMessage =
                    "Помилка завантаження фотографії"
            }

            selectedPhoto = nil
        }

        // Повідомлення про недоступність камери
        .alert(
            "Камера недоступна",
            isPresented: $showCameraError
        ) {

            Button("OK", role: .cancel) { }

        } message: {

            Text(cameraErrorMessage)
        }
    }

    // Перевірка доступу до камери
    @MainActor
    private func openCamera() async {

        // Перевірка фізичної наявності камери
        guard UIImagePickerController
            .isSourceTypeAvailable(.camera) else {

            cameraErrorMessage =
                "Камера недоступна на цьому пристрої."

            showCameraError = true

            return
        }

        // Отримання дозволу користувача
        let permission = await AVCaptureDevice
            .requestAccess(for: .video)

        if permission {

            showCamera = true

        } else {

            cameraErrorMessage =
                "Дозвольте доступ до камери в налаштуваннях iPhone."

            showCameraError = true
        }
    }
}
