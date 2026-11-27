import UIKit

/// Downloads images with URLSession and builds them with UIImage(data:). No third-party libraries.
final class ImageLoader {
    static let shared = ImageLoader()

    private let cache = NSCache<NSURL, UIImage>()

    /// The completion handler may be called on a background thread.
    /// Returns the running task so the caller can cancel it.
    @discardableResult
    func loadImage(from url: URL, completion: @escaping (UIImage?) -> Void) -> URLSessionDataTask? {
        if let cached = cache.object(forKey: url as NSURL) {
            completion(cached)
            return nil
        }

        let task = URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data = data, let image = UIImage(data: data) else {
                completion(nil)
                return
            }
            self?.cache.setObject(image, forKey: url as NSURL)
            completion(image)
        }
        task.resume()
        return task
    }
}
