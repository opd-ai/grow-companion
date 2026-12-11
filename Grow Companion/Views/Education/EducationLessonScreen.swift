//
//  EducationLessonScreen.swift
//  Grow Companion
//
//  One lesson: its checklist, the place it applies to and its read state. It
//  is opened from the library and from the "Learn why" links on rule and care
//  cards, so it loads its own progress and its own apply destination.
//

import SwiftUI
import SwiftData

struct EducationLessonScreen: View {
    let lesson: EducationLesson

    @Query(sort: \GrowProfile.createdAt, order: .reverse) private var profiles: [GrowProfile]
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    @Query(sort: \Plant.plantedAt, order: .reverse) private var plants: [Plant]

    @State private var progress = EducationReadingProgress.empty

    private var isRead: Bool { progress.isRead(lesson.id) }

    private var readLabel: String {
        guard let readAt = progress.date(for: lesson.id) else { return String(localized: "Read") }
        return String(localized: "Read on \(Format.shortDate(readAt))")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Pill(text: lesson.topic.title, systemImage: lesson.topic.systemImage)
                    Text(lesson.title)
                        .font(Theme.serif(30))
                        .foregroundStyle(Theme.ink)
                    Text(lesson.summary)
                        .font(Theme.sans(15))
                        .foregroundStyle(Theme.secondaryInk)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Reviewed \(lesson.reviewedLabel)")
                        .font(Theme.sans(11, weight: .semibold))
                        .foregroundStyle(Theme.tertiaryInk)
                }

                if let citation = lesson.rulePackCitation {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "checkmark.shield")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Theme.primary)
                        Text(citation)
                            .font(Theme.sans(12))
                            .foregroundStyle(Theme.secondaryInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .growCard(fill: Theme.amberSoft, padding: 14)
                    .accessibilityElement(children: .combine)
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader("Quick checklist", subtitle: "Use this as a prompt in your own records")
                    ForEach(lesson.checklist, id: \.self) { item in
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.circle")
                                .foregroundStyle(Theme.primary)
                            Text(item)
                                .font(Theme.sans(14))
                                .foregroundStyle(Theme.ink)
                            Spacer()
                        }
                        .padding(.vertical, 4)
                    }
                }
                .growCard()

                NavigationLink {
                    applyDestination
                } label: {
                    HStack {
                        Image(systemName: "arrow.right.circle.fill")
                        Text("Apply to my grow")
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .font(Theme.sans(16, weight: .semibold))
                    .foregroundStyle(Theme.onHero)
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Theme.primary))
                }
                .buttonStyle(.plain)

                Button {
                    toggleRead()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: isRead ? "checkmark.circle.fill" : "circle")
                        Text(isRead ? readLabel : String(localized: "Mark lesson complete"))
                        Spacer(minLength: 0)
                    }
                    .font(Theme.sans(14, weight: .semibold))
                    .foregroundStyle(Theme.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: 16).stroke(Theme.primary.opacity(0.25)))
                }
                .buttonStyle(.plain)
                .accessibilityHint(isRead
                    ? String(localized: "Marks this lesson unread again.")
                    : String(localized: "Marks this lesson as read and records the date."))
            }
            .padding(20)
        }
        .scrollIndicators(.hidden)
        .background(Theme.background)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { progress = EducationProgressStore.load() }
    }

    @ViewBuilder
    private var applyDestination: some View {
        switch lesson.destination {
        case .room:
            if let room = rooms.first {
                RoomDetailView(room: room)
            } else {
                Text("Create a room to apply this lesson.").foregroundStyle(Theme.secondaryInk)
            }
        case .plant:
            if let plant = plants.first {
                PlantDetailView(plant: plant)
            } else {
                Text("Add a plant to apply this lesson.").foregroundStyle(Theme.secondaryInk)
            }
        case .compliance:
            if let profile = profiles.first {
                ComplianceView(profile: profile)
            } else {
                Text("Complete jurisdiction setup to apply this lesson.").foregroundStyle(Theme.secondaryInk)
            }
        }
    }

    private func toggleRead() {
        if progress.isRead(lesson.id) {
            progress = EducationProgressStore.markUnread(lesson.id)
        } else {
            progress = EducationProgressStore.markRead(lesson.id)
        }
    }
}

/// A "Learn why" row on a rule or care card, opening one bundled lesson.
struct LearnWhyLink: View {
    let lessonID: String

    var body: some View {
        if let lesson = EducationLibrary.lesson(withID: lessonID) {
            NavigationLink {
                EducationLessonScreen(lesson: lesson)
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "book")
                    Text("Learn why")
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                }
                .font(Theme.sans(13, weight: .semibold))
                .foregroundStyle(Theme.primary)
                .padding(.top, 4)
            }
            .buttonStyle(.plain)
        }
    }
}
