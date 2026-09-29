import UIKit

/// 비단을 그리는 데 필요한 재료. 전부 플레이어가 남긴 것에서만 온다.
/// ImageRenderer는 동기로 그리므로 이미지를 미리 불러둔다.
struct SilkData {
    let name: String
    let wish: String?
    /// 흔적을 완성한 순서. 같은 곳을 가도 순서가 다르면 실 배열이 달라진다.
    let order: [NodeID]
    /// 아직 짜지 않은 실의 수. 무엇이었는지는 말하지 않는다.
    let unwovenCount: Int
    let startedAt: Date
    let ritualAt: Date?

    var panorama: UIImage?
    var lightPoints: [CGPoint] = []
    var merchantWords: String?
    var steps: Int?
    var handwriting: UIImage?
    var notebook: [String: String] = [:]
    var myth: [String] = []
    var choice: String?
    var letterRecipient: String?
    var letterReply: String?
    var sketch: UIImage?
    var sea: String?
    var waterLevels: [Float] = []
    var sunrise: UIImage?

    var temperature: Int? { notebook["temperature"].flatMap { Int($0) } }

    @MainActor
    static func make(from journey: Journey) -> SilkData {
        var data = SilkData(
            name: journey.playerName,
            wish: journey.wish,
            order: journey.visitOrder,
            unwovenCount: NodeID.independent.count - journey.visitOrder.count,
            startedAt: journey.startedAt,
            ritualAt: journey.ritualAt
        )

        func value(_ node: NodeID, _ slot: String) -> TraceValue? {
            journey.latest(node, slot)?.value
        }
        func image(_ node: NodeID, _ slot: String) -> UIImage? {
            guard case let .image(file)? = value(node, slot) else { return nil }
            return MediaStore.image(file)
        }

        data.panorama = image(.spacewalk, "panorama")
        if let light = image(.yeongildae, "light") {
            data.lightPoints = brightPoints(in: light)
        }
        if case let .text(words)? = value(.jukdo, "words") { data.merchantWords = words }
        if case let .number(steps)? = value(.spacewalk, "steps") { data.steps = steps }
        data.handwriting = image(.canal, "handwriting")
        if case let .form(fields)? = value(.steelworks, "notebook") { data.notebook = fields }
        if case let .ordering(order)? = value(.yeonohrang, "order") {
            data.myth = order.compactMap { Catalog.storyCards[safe: $0] }
        }
        if case let .choice(_, text)? = value(.oeosa, "choice") { data.choice = text }
        if case let .form(fields)? = value(.guryongpo, "letter") {
            data.letterRecipient = fields["recipient"]
            data.letterReply = fields["reply"]
        }
        data.sketch = image(.chilpo, "sketch")
        if case let .text(sea)? = value(.igari, "sea") { data.sea = sea }
        if case let .audio(_, _, levels)? = value(.bogyeongsa, "water") { data.waterLevels = levels }
        data.sunrise = image(.homigot, "sunrise")
        return data
    }

    /// 사진에서 가장 밝은 자리 몇 곳 (0...1 정규화, 왼쪽→오른쪽).
    /// 금실이 이 점들을 지나간다. 흔들린 사진이면 점도 흩어진다.
    static func brightPoints(in image: UIImage, count: Int = 7) -> [CGPoint] {
        guard let cgImage = image.cgImage else { return [] }
        let width = 32, height = 20
        var pixels = [UInt8](repeating: 0, count: width * height)
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress, width: width, height: height,
                bitsPerComponent: 8, bytesPerRow: width,
                space: CGColorSpaceCreateDeviceGray(),
                bitmapInfo: CGImageAlphaInfo.none.rawValue
            ) else { return false }
            context.interpolationQuality = .medium
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return [] }

        let ranked = pixels.indices.sorted { pixels[$0] > pixels[$1] }
        var picked: [(x: Int, y: Int)] = []
        for index in ranked where picked.count < count {
            let x = index % width, y = index / width
            if picked.allSatisfy({ abs($0.x - x) + abs($0.y - y) >= 4 }) {
                picked.append((x, y))
            }
        }
        return picked
            .map { CGPoint(x: (Double($0.x) + 0.5) / Double(width), y: (Double($0.y) + 0.5) / Double(height)) }
            .sorted { $0.x < $1.x }
    }
}
