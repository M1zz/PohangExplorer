import SwiftUI

/// 일관이 보내는 실사 사진. 누르면 크게 보고 출처를 확인할 수 있다.
struct PhotoBubble: View {
    let asset: String
    @State private var showsViewer = false

    private var credit: PhotoCredit? { PhotoCredits.credit(asset) }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Button {
                showsViewer = true
            } label: {
                Image(asset)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 250, height: 180)
                    .clipShape(BubbleShape(incoming: true))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(credit?.caption ?? "사진")
            .accessibilityHint("크게 보기")

            if let credit {
                Text("\(credit.author) · \(credit.license)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
                    .frame(width: 250, alignment: .leading)
            }
        }
        .fullScreenCover(isPresented: $showsViewer) {
            PhotoViewer(asset: asset, credit: credit)
        }
    }
}

private struct PhotoViewer: View {
    let asset: String
    let credit: PhotoCredit?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()
            VStack(spacing: 16) {
                Spacer()
                Image(asset)
                    .resizable()
                    .scaledToFit()
                Spacer()
                if let credit {
                    VStack(spacing: 4) {
                        Text(credit.caption).font(.headline)
                        Link(credit.attribution, destination: credit.source)
                            .font(.caption)
                    }
                    .foregroundStyle(.white)
                    .tint(.white.opacity(0.7))
                    .padding(.bottom, 24)
                }
            }
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title)
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.white)
            }
            .padding()
            .accessibilityLabel("닫기")
        }
        .onTapGesture { dismiss() }
    }
}
