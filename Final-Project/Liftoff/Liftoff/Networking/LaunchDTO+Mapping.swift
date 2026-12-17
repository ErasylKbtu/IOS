import Foundation

// MARK: - DTO → модель приложения

extension LaunchDTO {
    /// Возвращает `nil`, если у запуска нет даты старта — без неё карточку не показать.
    func toDomain() -> Launch? {
        guard let netString = net, let netDate = Date(launchLibraryString: netString) else {
            return nil
        }
        // Имя в API выглядит как «Falcon 9 Block 5 | NROL-132».
        let nameParts = name.components(separatedBy: " | ")
        let configuration = rocket?.configuration

        return Launch(
            id: id,
            missionName: mission?.name ?? nameParts.last ?? name,
            rocketName: configuration?.name ?? nameParts.first ?? name,
            rocketFullName: configuration?.fullName ?? configuration?.name ?? nameParts.first ?? name,
            rocket: configuration?.toDomain(),
            agencyName: provider.map {
                Agency.displayName(id: $0.id, name: $0.name, abbreviation: $0.abbrev)
            } ?? "Неизвестное агентство",
            padName: pad?.name ?? "—",
            locationName: pad?.location?.name ?? "—",
            net: netDate,
            windowStart: windowStart.flatMap { Date(launchLibraryString: $0) },
            windowEnd: windowEnd.flatMap { Date(launchLibraryString: $0) },
            precision: netPrecision.flatMap { TimePrecision(rawValue: $0.id) } ?? .day,
            status: status.flatMap { LaunchStatus(rawValue: $0.id) } ?? .toBeDetermined,
            imageURL: image?.imageURL.flatMap { URL(string: $0) },
            thumbnailURL: image?.thumbnailURL.flatMap { URL(string: $0) },
            mission: makeMission(fallbackName: nameParts.last ?? name),
            weatherProbability: probability,
            videos: (videos ?? []).compactMap { $0.toDomain() },
            isWebcastLive: webcastLive ?? false
        )
    }
}

// MARK: - Mission

private extension LaunchDTO {
    func makeMission(fallbackName: String) -> MissionInfo {
        MissionInfo(
            name: mission?.name ?? fallbackName,
            type: mission?.type,
            description: mission?.description,
            orbitName: mission?.orbit?.name,
            orbitAbbreviation: mission?.orbit?.abbrev,
            customers: (mission?.agencies ?? []).map { agency in
                guard let abbrev = agency.abbrev, !abbrev.isEmpty else { return agency.name }
                return "\(agency.name) (\(abbrev))"
            },
            programs: (programs ?? []).compactMap(\.name),
            patchURL: missionPatches?.first?.imageURL.flatMap { URL(string: $0) },
            booster: rocket?.launcherStages?.first?.toDomain(),
            timeline: (timeline ?? []).compactMap { $0.toDomain() }
        )
    }
}

extension LauncherStageDTO {
    func toDomain() -> BoosterInfo {
        BoosterInfo(
            serialNumber: launcher?.serialNumber,
            flightNumber: launcherFlightNumber,
            isReused: reused,
            landingAttempt: landing?.attempt,
            landingLocation: landing?.location?.name,
            landingType: landing?.type?.abbrev
        )
    }
}

extension TimelineDTO {
    func toDomain() -> TimelineEvent? {
        guard let title = type?.abbrev,
              let offset = relativeTime.flatMap({ TimelineEvent.seconds(fromISODuration: $0) }) else {
            return nil
        }
        return TimelineEvent(title: title, offsetSeconds: offset)
    }
}

// MARK: - Rocket

extension RocketConfigurationDTO {
    /// Без названия ракету не показываем.
    func toDomain() -> RocketInfo? {
        guard let rocketName = name ?? fullName else { return nil }
        return RocketInfo(
            name: rocketName,
            fullName: fullName ?? rocketName,
            manufacturer: manufacturer?.name,
            description: description,
            imageURL: image?.imageURL.flatMap { URL(string: $0) },
            wikiURL: wikiURL.flatMap { URL(string: $0) },
            lengthMeters: length,
            diameterMeters: diameter,
            launchMassTons: launchMass,
            leoCapacityKg: leoCapacity,
            gtoCapacityKg: gtoCapacity,
            thrustKN: thrust,
            launchCostUSD: launchCost,
            maidenFlight: maidenFlight.flatMap { DateFormatter.apiDay.date(from: $0) },
            totalLaunches: totalLaunchCount ?? 0,
            successfulLaunches: successfulLaunches ?? 0,
            attemptedLandings: attemptedLandings ?? 0,
            successfulLandings: successfulLandings ?? 0,
            isReusable: reusable ?? false
        )
    }
}

extension VideoDTO {
    func toDomain() -> LaunchVideo? {
        guard let urlString = url, let videoURL = URL(string: urlString) else { return nil }
        let typeName = type?.name ?? ""
        return LaunchVideo(
            title: title ?? publisher ?? "Трансляция",
            url: videoURL,
            publisher: publisher,
            isOfficial: typeName.hasPrefix("Official"),
            startTime: startTime.flatMap { Date(launchLibraryString: $0) }
        )
    }
}
