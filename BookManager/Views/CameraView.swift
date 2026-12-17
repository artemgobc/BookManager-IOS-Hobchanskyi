import SwiftUI
import UIKit

struct CameraView: UIViewControllerRepresentable {

    // Функція отримання зробленої фотографії
    let onPhoto: (UIImage) -> Void

    // Закриття камери
    @Environment(\.dismiss) private var dismiss

    // Створення координатора
    func makeCoordinator() -> Coordinator {

        Coordinator(self)
    }

    // Створення системної камери
    func makeUIViewController(
        context: Context
    ) -> UIImagePickerController {

        let picker = UIImagePickerController()

        picker.sourceType = .camera

        picker.delegate = context.coordinator

        return picker
    }

    // Оновлення контролера
    func updateUIViewController(
        _ uiViewController: UIImagePickerController,
        context: Context
    ) {

    }

    // Обробка дій користувача
    final class Coordinator: NSObject,
                             UIImagePickerControllerDelegate,
                             UINavigationControllerDelegate {

        let parent: CameraView

        init(_ parent: CameraView) {

            self.parent = parent
        }

        // Отримання зробленої фотографії
        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info:
                [UIImagePickerController.InfoKey: Any]
        ) {

            if let image = info[.originalImage] as? UIImage {

                parent.onPhoto(image)
            }

            parent.dismiss()
        }

        // Скасування фотографування
        func imagePickerControllerDidCancel(
            _ picker: UIImagePickerController
        ) {

            parent.dismiss()
        }
    }
}
