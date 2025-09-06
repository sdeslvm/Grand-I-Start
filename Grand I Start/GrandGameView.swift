import Foundation
import SwiftUI

struct GrandEntryScreen: View {
    @StateObject private var loader: GrandWebLoader

    init(loader: GrandWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            GrandWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                GrandProgressIndicator(value: percent)
            case .failure(let err):
                GrandErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                GrandOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct GrandProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            GrandLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct GrandErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct GrandOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
