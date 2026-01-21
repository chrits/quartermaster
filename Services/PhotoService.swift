import SwiftUI
import PhotosUI

@MainActor
@Observable
final class PhotoService {
    var selectedPhotos: [PhotosPickerItem] = []
    var loadedImages: [Data] = []

    func loadPhotos() async {
        loadedImages = []

        for item in selectedPhotos {
            if let data = try? await item.loadTransferable(type: Data.self) {
                loadedImages.append(data)
            }
        }
    }

    func clearSelection() {
        selectedPhotos = []
        loadedImages = []
    }
}
