import SwiftUI

struct SignInView: View {
    @Environment(AppModel.self) private var appModel
    @State private var email = "hello@draftly.app"

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            Spacer()
            Text("Draftly")
                .font(.system(size: 42, weight: .black, design: .rounded))

            Text("Write anything fast, with ready-made templates and a clean editor.")
                .font(.title3)
                .foregroundStyle(.secondary)

            TextField("Email", text: $email)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.emailAddress)
                .padding()
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))

            Button {
                Task { await appModel.signIn(email: email) }
            } label: {
                HStack {
                    if appModel.isLoading { ProgressView().tint(.white) }
                    Text("Sign In to Continue").fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue, in: RoundedRectangle(cornerRadius: 16))
                .foregroundStyle(.white)
            }

            if let error = appModel.lastError {
                Text(error).font(.footnote).foregroundStyle(.red)
            }
            Spacer()
        }
        .padding(24)
        .background(
            LinearGradient(
                colors: [Color(red: 0.95, green: 0.98, blue: 1), Color(red: 1, green: 0.96, blue: 0.92)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
    }
}
