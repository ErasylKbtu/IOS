import Foundation

extension Notification.Name {
    /// Избранное изменилось — экраны перерисовывают звёздочки и список.
    static let favoritesDidChange = Notification.Name("FavoritesStore.didChange")
}

/// Избранные запуски и напоминания. Сохраняются в UserDefaults в виде JSON.
final class FavoritesStore {
    static let shared = FavoritesStore()

    private let defaults: UserDefaults
    private let storageKey = "liftoff.favorites.v1"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private(set) var items: [SavedLaunch] = []

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    // MARK: - Reading

    func contains(_ launchID: String) -> Bool {
        items.contains { $0.launch.id == launchID }
    }

    func item(for launchID: String) -> SavedLaunch? {
        items.first { $0.launch.id == launchID }
    }

    /// Фильтрация с замыканием: `store.items(where: { $0.launch.isUpcoming })`.
    func items(where isIncluded: (SavedLaunch) -> Bool) -> [SavedLaunch] {
        items
            .filter(isIncluded)
            .sorted { $0.launch.net < $1.launch.net }
    }

    // MARK: - Writing

    /// Добавляет или убирает запуск. Возвращает новое состояние «в избранном».
    @discardableResult
    func toggle(_ launch: Launch) -> Bool {
        if contains(launch.id) {
            remove(launchID: launch.id)
            return false
        }
        items.append(SavedLaunch(launch: launch, reminder: nil, savedAt: Date()))
        save()
        return true
    }

    func remove(launchID: String) {
        items.removeAll { $0.launch.id == launchID }
        save()
    }

    /// Сохраняет напоминание. Запуск с напоминанием автоматически попадает в избранное.
    func setReminder(_ reminder: Reminder?, for launch: Launch) {
        if let index = items.firstIndex(where: { $0.launch.id == launch.id }) {
            items[index].reminder = reminder
            items[index].launch = launch
        } else if reminder != nil {
            items.append(SavedLaunch(launch: launch, reminder: reminder, savedAt: Date()))
        }
        save()
    }

    /// Обновляет сохранённые копии свежими данными из API (дата старта часто переносится).
    func refresh(with launches: [Launch]) {
        var changed = false
        for launch in launches {
            guard let index = items.firstIndex(where: { $0.launch.id == launch.id }),
                  items[index].launch != launch else { continue }
            items[index].launch = launch
            changed = true
        }
        if changed {
            save()
        }
    }

    // MARK: - Persistence

    private func load() {
        guard let data = defaults.data(forKey: storageKey),
              let saved = try? decoder.decode([SavedLaunch].self, from: data) else {
            return
        }
        items = saved
    }

    private func save() {
        if let data = try? encoder.encode(items) {
            defaults.set(data, forKey: storageKey)
        }
        NotificationCenter.default.post(name: .favoritesDidChange, object: self)
    }
}
