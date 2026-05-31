import SwiftUI

struct ButtonAuthorization:ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .frame(width: 352 , height: 44)
            .background(Color(.black).opacity(0.8))
            .cornerRadius(8)
    }
}


