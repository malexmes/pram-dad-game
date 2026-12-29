import AuthenticationServices
import SwiftUI

/// The sign-in. Nobody has to use it, nothing is ticked in advance, and leaving is as easy as joining.
struct Join: View {
    @EnvironmentObject var g: Director
    @ObservedObject private var a = Account.shared
    @State private var age = ""
    @State private var gender = Member.genders[0]
    @State private var agree = false
    @State private var sure = false
    @State private var gone = false
    private let young = "Under 18"

    var body: some View {
        Page(
            title: a.member == nil ? "Sign in" : "You're in", note: "Only if you'd like to. The game's the same.",
            back: { g.go(.settings) }
        ) {
            if gone {
                box("All gone", "Your account and everything in it has been deleted. Thank you for helping.")
            }
            if let m = a.member { joined(m) } else { form }
            if let t = a.trouble { box("Sorry", t) }
        } foot: {
            EmptyView()
        }
    }
    private func box(_ title: String, _ text: String) -> some View {
        Card(hole: false) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(.loud(18))
                Text(text).font(.text(16)).fixedSize(horizontal: false, vertical: true)
            }.frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    private func ask(_ title: String, _ pick: Binding<String>, _ from: [String]) -> some View {
        HStack {
            Text(title).font(.text(17, bold: true))
            Spacer()
            Picker(title, selection: pick) { ForEach(from, id: \.self) { Text($0.isEmpty ? "Choose" : $0).tag($0) } }
                .pickerStyle(.menu).tint(Ink.green)
        }
    }
    @ViewBuilder private var form: some View {
        Card(hole: false) {
            VStack(spacing: 10) {
                ask("Your age", $age, [""] + [young] + Member.ages)
                ask("You are", $gender, Member.genders)
            }
        }
        if age == young {
            box(
                "You're all set",
                "Signing in is for people aged 18 and over. Every bit of the game is yours to play, and we keep nothing.")
        } else {
            Card(hole: false) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(
                        "It helps us make the game funnier. We keep those two answers, plus which days you play, for how long, your best score and whether you laughed. Not your name, your email address or where you are."
                    ).font(.text(16)).fixedSize(horizontal: false, vertical: true)
                    Toggle("Yes, that's fine", isOn: $agree).font(.text(17, bold: true)).tint(Ink.green)
                }
            }
            button.disabled(age.isEmpty || !agree || a.busy).opacity(age.isEmpty || !agree ? 0.4 : 1)
        }
        policy
    }
    @ViewBuilder private var policy: some View {
        if let u = Account.policy {
            Link("Privacy policy", destination: u).font(.text(17, bold: true)).tint(Ink.green).frame(minHeight: 44)
        }
    }
    @ViewBuilder private var button: some View {
        #if ACCOUNT
            SignInWithAppleButton(.signIn) {
                $0.requestedScopes = []
            } onCompletion: { r in
                switch r {
                case .success(let s): if let c = s.credential as? ASAuthorizationAppleIDCredential { join(c.user) }
                case .failure(let e):
                    if (e as? ASAuthorizationError)?.code != .canceled {
                        a.trouble = "That didn't work just then. Please try again."
                    }
                }
            }.signInWithAppleButtonStyle(.black).frame(height: 54)
        #else
            Button("Sign in (test only)") { join("test") }.buttonStyle(BigButton(fill: Ink.ink))
        #endif
    }
    private func join(_ user: String) {
        gone = false
        a.trouble = nil
        Task { await a.join(user: user, age: age, gender: gender) }
    }
    @ViewBuilder private func joined(_ m: Member) -> some View {
        box("Thank you!", "You're helping to make this funnier. Age: \(m.age). You are: \(m.gender.lowercased()).")
        ShareLink(item: a.copy) { Text("See everything we keep") }.buttonStyle(BigButton(fill: Ink.paper, ink: Ink.ink))
        policy
        Button("Delete my account") { sure = true }.font(.text(16, bold: true)).foregroundStyle(Ink.red).frame(minHeight: 44)
            .disabled(a.busy).confirmationDialog(
                "This deletes your account and everything in it. Your medals stay on this phone.", isPresented: $sure,
                titleVisibility: .visible
            ) {
                Button("Delete my account", role: .destructive) { Task { gone = await a.leave() } }
            }
    }
}

/// After a day out, one question, only for people who have signed in.
struct Laughed: View {
    @ObservedObject private var a = Account.shared
    @State private var said = false
    var body: some View {
        if a.member != nil {
            Card(hole: false) {
                VStack(spacing: 10) {
                    Text(said ? "Thank you! That really helps." : "Did today make you laugh?").font(.loud(18))
                    if !said {
                        ForEach(["Out loud", "A smile", "Not today"], id: \.self) { t in
                            Button(t) {
                                a.note { $0.laughed(t) }
                                said = true
                            }.buttonStyle(BigButton(fill: Ink.paper, ink: Ink.ink))
                        }
                    }
                }.frame(maxWidth: .infinity)
            }
        }
    }
}
