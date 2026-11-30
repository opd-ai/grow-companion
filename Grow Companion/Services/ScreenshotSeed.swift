//
//  ScreenshotSeed.swift
//  Grow Companion
//
//  A small, realistic grow for the screenshot harness, so the captured screens
//  show the app with records in it instead of empty states.
//
//  Debug builds only. It writes nothing unless the app is launched with
//  `-seedScreenshotGrow`, and nothing at all when a grow already exists, so it
//  can never touch a grower's own records.
//

#if DEBUG

import Foundation
import SwiftData

enum ScreenshotSeed {
    static let launchArgument = "-seedScreenshotGrow"

    static var isRequested: Bool {
        ProcessInfo.processInfo.arguments.contains(launchArgument)
    }

    static func seedIfRequested(in context: ModelContext) {
        guard isRequested else { return }
        seed(in: context)
    }

    static func seed(in context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<GrowProfile>())) ?? []
        guard existing.isEmpty else { return }

        let now = Date()
        let calendar = Calendar.current

        func daysAgo(_ days: Int) -> Date {
            calendar.date(byAdding: .day, value: -days, to: now) ?? now
        }

        func hoursAgo(_ hours: Int) -> Date {
            calendar.date(byAdding: .hour, value: -hours, to: now) ?? now
        }

        // MARK: Profile

        let profile = GrowProfile(
            ageConfirmed: true,
            ageAttestedAt: daysAgo(120),
            stateCode: "CA",
            stateName: "California",
            countyOrCity: "Los Angeles County",
            residenceType: .singleFamily,
            landlordConsent: false,
            experienceLevel: .intermediate,
            onboardingCompletedAt: daysAgo(90),
            jurisdictionConfirmedAt: daysAgo(120),
            educationOnly: false,
            createdAt: daysAgo(120)
        )
        context.insert(profile)

        // MARK: Rooms

        let flowerTent = Room(
            name: "4x4 Flower Tent",
            type: .tent,
            isIndoor: true,
            lightType: "LED bar",
            lightWatts: 480,
            lightFixture: .led,
            canopySquareMeters: 1.49,
            canopyDistanceMeters: 0.45,
            canopyDistanceMeasuredAt: daysAgo(5),
            canopyDistanceSource: .manual,
            canopyDistanceStage: .flower,
            lightsOnMinutes: 480,
            lightsOffMinutes: 1200,
            createdAt: daysAgo(90)
        )
        flowerTent.feedTargetPH = 6.1
        flowerTent.feedTargetEC = 1.8
        context.insert(flowerTent)

        let vegCloset = Room(
            name: "Veg Closet",
            type: .closet,
            isIndoor: true,
            lightType: "LED",
            lightWatts: 120,
            lightFixture: .led,
            canopySquareMeters: 0.56,
            canopyDistanceMeters: 0.6,
            canopyDistanceMeasuredAt: daysAgo(12),
            canopyDistanceSource: .lidar,
            canopyDistanceStage: .veg,
            lightsOnMinutes: 1080,
            lightsOffMinutes: 360,
            createdAt: daysAgo(60)
        )
        vegCloset.feedTargetPH = 5.9
        vegCloset.feedTargetEC = 1.2
        context.insert(vegCloset)

        // MARK: Strains

        let blueDream = Strain(
            name: "Blue Dream",
            breeder: "Humboldt Seed Organization",
            type: .hybrid,
            expectedFloweringWeeks: 9,
            notes: "Sativa-leaning hybrid that stretches through the first weeks of flower."
        )
        context.insert(blueDream)

        let northernLights = Strain(
            name: "Northern Lights",
            breeder: "Sensi Seeds",
            type: .indica,
            expectedFloweringWeeks: 7,
            notes: "Compact and forgiving, and it finishes quickly."
        )
        context.insert(northernLights)

        let sourDiesel = Strain(
            name: "Sour Diesel",
            breeder: "Reservoir Seeds",
            type: .sativa,
            expectedFloweringWeeks: 10,
            notes: "Tall sativa that needs headroom."
        )
        context.insert(sourDiesel)

        // MARK: Plants

        let flowerOne = Plant(
            name: "Blue Dream no. 1",
            strainName: "Blue Dream",
            origin: .seed,
            stage: .flower,
            container: "7 gallon fabric pot",
            plantedAt: daysAgo(72),
            notes: "Topped once at the fifth node; canopy is even across the net.",
            isMother: false,
            room: flowerTent,
            strain: blueDream
        )
        context.insert(flowerOne)

        let flowerTwo = Plant(
            name: "Blue Dream no. 2",
            strainName: "Blue Dream",
            origin: .clone,
            stage: .flower,
            container: "5 gallon fabric pot",
            plantedAt: daysAgo(64),
            notes: "Clone taken from no. 1 before the flip.",
            isMother: false,
            room: flowerTent,
            strain: blueDream,
            mother: flowerOne
        )
        context.insert(flowerTwo)

        let vegOne = Plant(
            name: "Northern Lights no. 1",
            strainName: "Northern Lights",
            origin: .seed,
            stage: .veg,
            container: "3 gallon fabric pot",
            plantedAt: daysAgo(31),
            notes: "Short internodes, no training yet.",
            isMother: false,
            room: vegCloset,
            strain: northernLights
        )
        context.insert(vegOne)

        let harvested = Plant(
            name: "Sour Diesel no. 1",
            strainName: "Sour Diesel",
            origin: .seed,
            stage: .harvest,
            container: "7 gallon fabric pot",
            plantedAt: daysAgo(101),
            notes: "Chopped at day 70 of flower after a trichome check.",
            isMother: false,
            room: flowerTent,
            strain: sourDiesel
        )
        harvested.wetWeightGrams = 184
        harvested.dryWeightGrams = 42
        harvested.harvestedAt = daysAgo(7)
        harvested.harvestDisposition = .retained
        context.insert(harvested)

        let stageHistory: [(Plant, [(PlantStage, Int)])] = [
            (flowerOne, [(.seed, 72), (.veg, 50), (.flower, 30)]),
            (flowerTwo, [(.clone, 64), (.veg, 46), (.flower, 25)]),
            (vegOne, [(.seed, 31), (.veg, 20)]),
            (harvested, [(.seed, 101), (.veg, 80), (.flower, 70), (.harvest, 7)])
        ]

        for (plant, events) in stageHistory {
            for (stage, days) in events {
                context.insert(StageEvent(stage: stage, date: daysAgo(days), plant: plant))
            }
        }

        // MARK: Environment readings

        for step in 0..<24 {
            let date = hoursAgo(step * 12)
            let swing = Double(step % 4) * 0.4
            context.insert(
                EnvironmentReading(
                    date: date,
                    temperatureC: 24.2 + swing,
                    humidityPercent: 54 - swing * 3,
                    lightPPFD: step % 2 == 0 ? 780 : 0,
                    room: flowerTent
                )
            )
            context.insert(
                EnvironmentReading(
                    date: date,
                    temperatureC: 22.6 + swing,
                    humidityPercent: 62 - swing * 2,
                    lightPPFD: step % 2 == 0 ? 240 : 0,
                    room: vegCloset
                )
            )
        }

        // MARK: Feeds and calibrations

        for step in 0..<8 {
            context.insert(
                FeedEvent(
                    date: daysAgo(step * 2),
                    kind: step % 2 == 0 ? .water : .feed,
                    volumeLiters: 2.4,
                    phIn: 6.05 + (Double(step % 3) * 0.03),
                    ecIn: 1.7 + (Double(step % 2) * 0.1),
                    phRunoff: 6.2,
                    ecRunoff: 2.1,
                    note: step % 2 == 0 ? "Plain water to runoff." : "Feed at 1.8 EC.",
                    room: flowerTent
                )
            )
        }

        for step in 0..<3 {
            context.insert(
                CalibrationEvent(
                    date: daysAgo(step * 21),
                    meter: step % 2 == 0 ? .phMeter : .ecProbe,
                    reading: step % 2 == 0 ? 7.01 : 1.41,
                    note: "Two-point check.",
                    nextDueDate: daysAgo(step * 21 - 21),
                    room: flowerTent
                )
            )
        }

        // MARK: Reminders

        context.insert(
            CareReminder(
                title: "Water the flower tent",
                kind: .water,
                timeOfDayMinutes: 540,
                repeatDays: 2,
                nextDueDate: daysAgo(1),
                room: flowerTent
            )
        )
        context.insert(
            CareReminder(
                title: "Check reservoir EC",
                kind: .feed,
                timeOfDayMinutes: 600,
                repeatDays: 7,
                nextDueDate: daysAgo(0),
                room: flowerTent
            )
        )
        context.insert(
            CareReminder(
                title: "Take a canopy reading",
                kind: .reading,
                timeOfDayMinutes: 480,
                repeatDays: 3,
                nextDueDate: now,
                room: flowerTent
            )
        )
        context.insert(
            CareReminder(
                title: "Water the veg closet",
                kind: .water,
                timeOfDayMinutes: 540,
                repeatDays: 3,
                nextDueDate: daysAgo(-2),
                room: vegCloset
            )
        )

        // MARK: Journal

        context.insert(
            JournalEntry(
                kind: .observation,
                text: "Canopy is level after the last tuck. No pests on the undersides.",
                tag: .healthy,
                createdAt: daysAgo(1),
                plant: flowerOne,
                room: flowerTent
            )
        )
        context.insert(
            JournalEntry(
                kind: .note,
                text: "Raised the light to 45 cm after the stretch slowed down.",
                createdAt: daysAgo(4),
                plant: flowerTwo,
                room: flowerTent
            )
        )
        context.insert(
            JournalEntry(
                kind: .observation,
                text: "Two lower leaves yellowing on the veg plant. Watching before changing the feed.",
                tag: .yellowing,
                createdAt: daysAgo(6),
                plant: vegOne,
                room: vegCloset
            )
        )
        context.insert(
            JournalEntry(
                kind: .note,
                text: "Sour Diesel dried at 42 g. Jarred for curing with a hygrometer.",
                createdAt: daysAgo(5),
                plant: harvested,
                room: flowerTent
            )
        )

        // MARK: Equipment

        let filter = Equipment(
            name: "Carbon filter",
            serviceIntervalDays: 90,
            lastServicedAt: daysAgo(120),
            room: flowerTent
        )
        context.insert(filter)
        context.insert(
            ServiceRecord(date: daysAgo(120), note: "Replaced the pre-filter.", equipment: filter)
        )

        let fan = Equipment(
            name: "Circulation fan",
            serviceIntervalDays: 180,
            lastServicedAt: daysAgo(30),
            room: flowerTent
        )
        context.insert(fan)

        // MARK: Goals

        context.insert(
            GrowGoal(
                dryYieldTargetGrams: 250,
                floweringWeeksTarget: 9,
                loggingCompletenessTargetPercent: 80,
                createdAt: daysAgo(60),
                updatedAt: daysAgo(3)
            )
        )

        try? context.save()
    }
}

#endif
