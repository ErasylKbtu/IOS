import Foundation

/// Состояние экрана со списком. Экран переключает видимость вью через `switch`.
enum ViewState: Equatable {
    case loading
    case loaded
    case empty(String)
    case error(String)
}
