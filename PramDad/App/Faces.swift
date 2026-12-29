import SwiftUI

/// Portraits of the six families, taken from the same people who walk the streets.
enum Face {
    private static let store = NSCache<NSString, UIImage>()
    static func picture(_ name: String) -> Image {
        if let i = store.object(forKey: name as NSString) { return Image(uiImage: i) }
        guard let i = UIImage(named: "face_" + name + ".jpg") else { return Image(systemName: "face.smiling") }
        store.setObject(i, forKey: name as NSString)
        return Image(uiImage: i)
    }
}

struct DadFace: View {
    let family: Int
    var body: some View { Face.picture("dad_" + Family.id(family)).resizable().scaledToFit().clipShape(Circle()) }
}

/// The baby as she is now, in the mood she is in now.
struct BabyFace: View {
    var mood: BabyMood, look = Look(), older = false
    private var name: String {
        switch mood {
        case .happy, .proud: "happy"
        case .calm, .sad: "calm"
        case .crying: "crying"
        case .asleep: "asleep"
        case .amazed: "amazed"
        }
    }
    var body: some View {
        Face.picture((older ? "tot_" : "baby_") + Family.id(look.baby) + "_" + name).resizable().scaledToFit().clipShape(Circle())
            .accessibilityLabel(mood == .crying ? "The baby is crying" : mood == .asleep ? "The baby is asleep" : "The baby")
    }
}
