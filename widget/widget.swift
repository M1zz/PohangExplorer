import SwiftUI
import WidgetKit

/// 호미곶 다음 일출. 제사는 이 시각에만 열린다.
struct SunriseEntry: TimelineEntry {
    let date: Date
    let sunrise: Date?
}

struct SunriseProvider: TimelineProvider {
    func placeholder(in context: Context) -> SunriseEntry {
        SunriseEntry(date: .now, sunrise: SunClock.nextSunrise())
    }

    func getSnapshot(in context: Context, completion: @escaping (SunriseEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SunriseEntry>) -> Void) {
        let now = Date()
        let sunrise = SunClock.nextSunrise(after: now)
        // 제사 창이 닫히면 다음 날 일출로 넘어간다.
        let refresh = sunrise?.addingTimeInterval(SunClock.openAfter + 60)
            ?? now.addingTimeInterval(6 * 60 * 60)
        completion(Timeline(entries: [SunriseEntry(date: now, sunrise: sunrise)], policy: .after(refresh)))
    }
}

struct SunriseWidgetView: View {
    let entry: SunriseEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: "sunrise.fill")
                Text("호미곶 일출")
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(Color(red: 0.85, green: 0.34, blue: 0.23))

            Spacer(minLength: 0)

            if let sunrise = entry.sunrise {
                Text(sunrise, style: .time)
                    .font(.system(size: 30, weight: .semibold, design: .serif))
                    .minimumScaleFactor(0.6)
                if sunrise > entry.date {
                    Text(sunrise, style: .relative)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                } else {
                    Text("지금 제사가 열려 있어요")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            } else {
                Text("—").font(.title)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct SunriseWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "SunriseWidget", provider: SunriseProvider()) { entry in
            SunriseWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("호미곶 일출")
        .description("제사가 열리는 다음 일출 시각을 보여줘요.")
        .supportedFamilies([.systemSmall])
    }
}

#Preview(as: .systemSmall) {
    SunriseWidget()
} timeline: {
    SunriseEntry(date: .now, sunrise: SunClock.nextSunrise())
}
