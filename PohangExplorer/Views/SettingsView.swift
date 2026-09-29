import SwiftUI

struct SettingsView: View {
    @Environment(JourneyStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var confirmReset = false
    @AppStorage("haptics.enabled") private var hapticsEnabled = true

    #if DEBUG
    @AppStorage("debug.ignoreSunrise") private var ignoreSunrise = false
    @AppStorage("debug.ignoreLocation") private var ignoreLocation = false
    #endif

    var body: some View {
        NavigationStack {
            Form {
                Section("영일 프로젝트") {
                    LabeledContent("시작한 날", value: store.journey.startedAt.formatted(date: .abbreviated, time: .omitted))
                    if let sunrise = SunClock.nextSunrise() {
                        LabeledContent("호미곶 다음 일출", value: sunrise.koreanDayTime)
                    }
                }

                Section {
                    Toggle("햅틱", isOn: $hapticsEnabled)
                } footer: {
                    Text("일관의 글이 써질 때 손끝에 가볍게 전해져요.")
                }

                Section {
                    Text("사진, 녹음, 손글씨, 문장은 이 기기 안에만 저장돼요. 어디로도 보내지 않아요.")
                    Text("위치는 지점에 도착했는지 확인할 때 한 번씩만 봐요. 기록하지 않아요.")
                    Text("비단을 공유할 때만, 직접 고른 곳으로 이미지가 나가요.")
                } header: {
                    Text("기록과 개인정보")
                }
                .font(.footnote)

                Section {
                    ForEach(PhotoCredits.all) { credit in
                        Link(destination: credit.source) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(credit.caption).foregroundStyle(.primary)
                                Text(credit.attribution).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                } header: {
                    Text("사진 출처")
                } footer: {
                    Text("대화 속 실사 사진은 위키미디어 공용에서 상업적 이용이 허용된 사진이에요. 누르면 원본과 라이선스를 볼 수 있어요.")
                }

                Section {
                    Text("점수, 등급, 순위는 없어요. 더 좋은 비단은 없고, 다른 비단만 있어요.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section {
                    Button("여정 처음부터", role: .destructive) { confirmReset = true }
                } footer: {
                    Text("남긴 흔적과 대화가 모두 지워져요. 되돌릴 수 없어요.")
                }

                #if DEBUG
                Section("개발용") {
                    Toggle("일출 잠금 무시", isOn: $ignoreSunrise)
                    Toggle("도착 확인 건너뛰기", isOn: $ignoreLocation)
                }
                #endif
            }
            .navigationTitle("설정")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("완료") { dismiss() }
                }
            }
            .confirmationDialog("여정을 처음부터 시작할까요?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("모두 지우고 처음부터", role: .destructive) {
                    store.reset()
                    dismiss()
                }
            }
        }
    }
}
