import UIKit

/// 사진·손글씨·녹음 파일을 기기 안에만 보관한다. 서버로 보내지 않는다.
enum MediaStore {
    static let directory: URL = {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let url = base.appendingPathComponent("Journey/media", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()

    static func url(_ file: String) -> URL {
        directory.appendingPathComponent(file)
    }

    static func newAudioURL() -> URL {
        url("\(UUID().uuidString).m4a")
    }

    /// 사진은 긴 변 2048px JPEG로 줄여 저장한다.
    static func savePhoto(_ image: UIImage) throws -> String {
        let resized = image.resized(maxSide: 2048)
        guard let data = resized.jpegData(compressionQuality: 0.85) else { throw MediaError.encoding }
        let file = "\(UUID().uuidString).jpg"
        try data.write(to: url(file), options: .atomic)
        return file
    }

    /// 손글씨·손그림은 투명 배경을 살리려고 PNG로 저장한다.
    static func saveDrawing(_ image: UIImage) throws -> String {
        guard let data = image.pngData() else { throw MediaError.encoding }
        let file = "\(UUID().uuidString).png"
        try data.write(to: url(file), options: .atomic)
        return file
    }

    static func image(_ file: String) -> UIImage? {
        if let cached = cache.object(forKey: file as NSString) { return cached }
        guard let image = UIImage(contentsOfFile: url(file).path) else { return nil }
        cache.setObject(image, forKey: file as NSString)
        return image
    }

    static func removeAll() {
        cache.removeAllObjects()
        try? FileManager.default.removeItem(at: directory)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    private static let cache = NSCache<NSString, UIImage>()

    enum MediaError: LocalizedError {
        case encoding
        var errorDescription: String? { "파일을 저장하지 못했어요." }
    }
}

extension UIImage {
    func resized(maxSide: CGFloat) -> UIImage {
        let longest = max(size.width, size.height)
        guard longest > maxSide else { return self }
        let scale = maxSide / longest
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: target, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: target))
        }
    }
}
