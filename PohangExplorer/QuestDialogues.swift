import Foundation

// MARK: - 퀘스트 대화 데이터
struct QuestDialogues {

    // MARK: - 교통수단별 첫 퀘스트 대화
    static func getStartingDialogues(transportation: TourCourse.TransportationType, courseName: String) -> QuestDialogue {
        switch transportation {
        case .train:
            return trainStartDialogue(courseName: courseName)
        case .bus:
            return busStartDialogue(courseName: courseName)
        case .car:
            return carStartDialogue(courseName: courseName)
        case .other:
            return otherStartDialogue(courseName: courseName)
        }
    }

    // MARK: - 기차역 시작 대화
    private static func trainStartDialogue(courseName: String) -> QuestDialogue {
        QuestDialogue(
            questId: "train_start",
            introDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "탐정님, 포항역에 무사히 도착하셨습니까?",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "첫 번째 임무는 간단합니다. 포항역 건물의 사진을 찍어주세요.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "용의자 '그림자'가 이곳을 지나간 흔적을 찾아야 합니다. 역 주변을 면밀히 살펴보세요.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            successDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "잘하셨습니다! 사진을 확인했습니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "흥미롭군요... 사진 속에서 수상한 발자국이 보입니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "이 발자국은 '\(courseName)' 방향으로 이어지고 있습니다. 다음 지점으로 이동하세요!",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            failureDialogues: nil
        )
    }

    // MARK: - 버스터미널 시작 대화
    private static func busStartDialogue(courseName: String) -> QuestDialogue {
        QuestDialogue(
            questId: "bus_start",
            introDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "탐정님, 포항시외버스터미널에 도착하셨군요.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "목격자 증언에 따르면 용의자가 이 터미널을 이용했다고 합니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "증거 확보를 위해 터미널 건물 사진을 찍어주세요.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            successDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "훌륭합니다! 증거를 확보했습니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "목격자",
                    text: "잠깐만요... 수상한 사람을 봤어요. 검은 옷을 입고 '\(courseName)' 쪽으로 갔습니다!",
                    speakerIcon: "person.fill.questionmark"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "좋은 정보입니다. 즉시 추적을 시작하세요!",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            failureDialogues: nil
        )
    }

    // MARK: - 자동차 IC 시작 대화
    private static func carStartDialogue(courseName: String) -> QuestDialogue {
        QuestDialogue(
            questId: "car_start",
            introDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "포항IC에 도착하셨습니다. 차량 이동 경로를 추적 중입니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "CCTV 분석 결과, 용의자의 차량이 이곳을 통과했습니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "현장 상황을 기록하기 위해 IC 주변 사진을 촬영해주세요.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            successDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "완벽합니다! 현장 기록을 저장했습니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "차량 추적 시스템이 반응하고 있습니다. 용의자는 '\(courseName)' 방향으로 도주 중입니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "시간이 촉박합니다. 신속하게 추격하세요!",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            failureDialogues: nil
        )
    }

    // MARK: - 기타 위치 시작 대화
    private static func otherStartDialogue(courseName: String) -> QuestDialogue {
        QuestDialogue(
            questId: "other_start",
            introDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "탐정님, 포항에 도착하셨군요. 현재 위치를 확인 중입니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "긴급 상황입니다. 용의자 '그림자'의 흔적이 도시 전역에서 발견되고 있습니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "먼저 현재 위치 주변의 증거를 수집해주세요. 주변 사진을 찍어 보내주십시오.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            successDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "수고하셨습니다. 사진 분석을 완료했습니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "흥미로운 단서를 발견했습니다. 용의자는 '\(courseName)' 지역에 관심이 있는 것 같습니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "다음 목표 지점으로 이동하여 수사를 계속하세요!",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            failureDialogues: nil
        )
    }

    // MARK: - 일반 미션 완료 대화
    static func getMissionDialogue(missionType: MissionType, isSuccess: Bool, nextLocation: String?) -> QuestDialogue {
        let questId = "mission_\(missionType.rawValue)_\(isSuccess ? "success" : "failure")"

        if isSuccess {
            let successMessages = getSuccessMessages(for: missionType, nextLocation: nextLocation)
            return QuestDialogue(
                questId: questId,
                introDialogues: [],
                successDialogues: successMessages,
                failureDialogues: nil
            )
        } else {
            let failureMessages = getFailureMessages(for: missionType)
            return QuestDialogue(
                questId: questId,
                introDialogues: [],
                successDialogues: [],
                failureDialogues: failureMessages
            )
        }
    }

    private static func getSuccessMessages(for type: MissionType, nextLocation: String?) -> [DialogueMessage] {
        let baseMessages = [
            DialogueMessage(
                speaker: "본부",
                text: "훌륭합니다! \(type.detectiveName) 임무를 완수하셨습니다.",
                speakerIcon: "antenna.radiowaves.left.and.right"
            )
        ]

        if let next = nextLocation {
            return baseMessages + [
                DialogueMessage(
                    speaker: "본부",
                    text: "다음 목표는 '\(next)'입니다. 용의자의 발자취를 계속 추적하세요!",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ]
        } else {
            return baseMessages + [
                DialogueMessage(
                    speaker: "본부",
                    text: "이것으로 모든 단서를 수집했습니다. 분석 결과를 기다려주세요.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ]
        }
    }

    private static func getFailureMessages(for type: MissionType) -> [DialogueMessage] {
        [
            DialogueMessage(
                speaker: "본부",
                text: "임무 실패입니다. \(type.detectiveName) 조건을 충족하지 못했습니다.",
                speakerIcon: "antenna.radiowaves.left.and.right"
            ),
            DialogueMessage(
                speaker: "본부",
                text: "다시 시도해주세요. 용의자를 놓칠 수 없습니다!",
                speakerIcon: "antenna.radiowaves.left.and.right"
            )
        ]
    }

    // MARK: - 시나리오별 장소 진입 대화
    static func getLocationDialogue(location: String, previousClue: String?) -> QuestDialogue {
        switch location {
        case "죽도시장":
            return 죽도시장_진입대화()
        case "영일대해수욕장":
            return 영일대_진입대화()
        case "포항운하":
            return 포항운하_진입대화()
        case "포항문화예술회관":
            return 문화예술회관_진입대화()
        default:
            return 기본_진입대화(location: location)
        }
    }

    // MARK: - 시나리오 2: 죽도시장
    private static func 죽도시장_진입대화() -> QuestDialogue {
        QuestDialogue(
            questId: "scenario_2_jukdo",
            introDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "탐정님, 포항역에서 발견한 메모를 분석했습니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "'전통의 향기를 찾아라'... 이건 죽도시장을 가리키는 것 같습니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "그림자가 시장에서 귀중한 골동품을 훔쳤다는 제보가 들어왔습니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "시장 상인들을 조사하고, 도난당한 물건의 행방을 추적하세요!",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            successDialogues: [
                DialogueMessage(
                    speaker: "상인",
                    text: "아, 그 수상한 사람 말이오? 검은 모자 쓰고 큰 가방 들고 있더군.",
                    speakerIcon: "person.fill"
                ),
                DialogueMessage(
                    speaker: "상인",
                    text: "우리 가게 골동품 하나 훔쳐가고는 바다 쪽으로 급하게 갔소!",
                    speakerIcon: "person.fill"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "훌륭합니다! 중요한 증언을 확보했네요.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "바다 쪽... 영일대해수욕장을 말하는 것 같습니다. 즉시 이동하세요!",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            failureDialogues: nil
        )
    }

    // MARK: - 시나리오 3: 영일대해수욕장
    private static func 영일대_진입대화() -> QuestDialogue {
        QuestDialogue(
            questId: "scenario_3_yeongilgae",
            introDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "탐정님, 영일대해수욕장에 도착하셨군요.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "정보원 제보에 따르면, 그림자가 이곳에서 비밀 거래를 한다고 합니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "해변을 면밀히 수색하고, 수상한 흔적을 찾아주세요.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "특히 영일대 스카이워크 주변을 중점적으로 조사하시기 바랍니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            successDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "잘하셨습니다! 스카이워크 아래에서 암호화된 메모를 발견했군요.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "분석팀",
                    text: "암호를 해독했습니다. '물길을 따라가라'...",
                    speakerIcon: "brain.head.profile"
                ),
                DialogueMessage(
                    speaker: "분석팀",
                    text: "이건 포항운하를 의미하는 것 같습니다!",
                    speakerIcon: "brain.head.profile"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "그림자가 도난품을 운하 어딘가에 숨겼을 가능성이 높습니다. 서둘러주세요!",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            failureDialogues: nil
        )
    }

    // MARK: - 시나리오 4: 포항운하
    private static func 포항운하_진입대화() -> QuestDialogue {
        QuestDialogue(
            questId: "scenario_4_canal",
            introDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "탐정님, 포항운하에 도착하셨습니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "이곳 어딘가에 도난당한 예술품이 숨겨져 있을 것입니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "운하 카페거리와 산책로를 샅샅이 수색해주세요.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "특히 조형물이나 벤치 주변을 주의깊게 살펴보시기 바랍니다!",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            successDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "대단합니다! 숨겨진 조형물 뒤에서 도난품 일부를 발견했군요!",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "그리고... 그림자가 남긴 최종 메시지도 발견했습니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "'문화의 전당에서 만나자. 진짜 게임은 이제부터다.'",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "문화의 전당... 포항문화예술회관입니다! 마지막 대결을 준비하세요!",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            failureDialogues: nil
        )
    }

    // MARK: - 시나리오 5: 포항문화예술회관 (최종)
    private static func 문화예술회관_진입대화() -> QuestDialogue {
        QuestDialogue(
            questId: "scenario_5_final",
            introDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "탐정님, 드디어 마지막 장소입니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "포항문화예술회관... 그림자가 이곳에서 기다리고 있을 것입니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "모든 증거를 수집하고, 범인을 체포할 준비를 하세요.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "그림자",
                    text: "...잘 따라왔군, 탐정. 하지만 이제 진짜 시험이 시작이야.",
                    speakerIcon: "person.fill.questionmark"
                )
            ],
            successDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "해냈습니다! 탐정님, 그림자를 체포하고 모든 도난품을 회수했습니다!",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "경찰청장",
                    text: "훌륭한 수사였습니다. 포항 시민들을 대표해 감사드립니다.",
                    speakerIcon: "star.circle.fill"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "이것으로 '문화의 도둑' 사건은 완전히 해결되었습니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "하지만... 포항에는 아직 해결되지 않은 사건들이 많습니다. 다음 임무를 기다려주세요!",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            failureDialogues: nil
        )
    }

    // MARK: - 기본 진입 대화 (fallback)
    private static func 기본_진입대화(location: String) -> QuestDialogue {
        QuestDialogue(
            questId: "default_location",
            introDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "탐정님, \(location)에 도착하셨군요.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                ),
                DialogueMessage(
                    speaker: "본부",
                    text: "이곳에서 수상한 흔적을 찾아주세요.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            successDialogues: [
                DialogueMessage(
                    speaker: "본부",
                    text: "잘하셨습니다! 중요한 단서를 발견했습니다.",
                    speakerIcon: "antenna.radiowaves.left.and.right"
                )
            ],
            failureDialogues: nil
        )
    }
}
