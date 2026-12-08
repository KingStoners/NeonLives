
import SwiftUI

struct ContentView: View {

    @EnvironmentObject var game: GameState

    var body: some View {

        GeometryReader { geometry in

            ZStack {

                GameWorld(game: game)
                    .ignoresSafeArea()

                VStack {

                    HStack {

                        VStack(alignment: .leading) {

                            Text("NEON LIVES")
                                .font(.title.bold())
                                .foregroundColor(.cyan)

                            Text("NEON DOWNTOWN")
                                .font(.caption)
                                .foregroundColor(.white)
                        }

                        Spacer()

                        VStack(alignment: .trailing) {

                            Text("$\(game.money)")
                                .foregroundColor(.green)
                                .font(.title2.bold())

                            Text("ENERGY \(game.energy)%")
                                .foregroundColor(.cyan)

                            Text("LOVE \(game.relationship)%")
                                .foregroundColor(.pink)

                            Text("DAY \(game.day)")
                                .foregroundColor(.white)
                        }
                    }
                    .padding()
                    .background(.black.opacity(0.7))

                    Spacer()

                    Text(game.notification)
                        .foregroundColor(.white)
                        .padding()
                        .background(.black.opacity(0.7))
                        .clipShape(Capsule())

                    HStack(alignment: .bottom) {

                        joystick
                            .frame(width: 140, height: 140)

                        Spacer()

                        VStack(alignment: .trailing) {

                            actionButton("WORK") {
                                game.work()
                            }

                            actionButton("COOK") {
                                game.cook()
                            }

                            actionButton("TALK") {
                                game.talk()
                            }

                            HStack {
                                actionButton("CLEAN") {
                                    game.clean()
                                }

                                actionButton("SLEEP") {
                                    game.sleep()
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
        }
        .ignoresSafeArea()
    }

    var joystick: some View {

        Circle()
            .fill(.black.opacity(0.65))
            .overlay(
                Circle().stroke(.cyan, lineWidth: 2)
            )
            .overlay(
                Circle()
                    .fill(.cyan)
                    .frame(width: 50, height: 50)
                    .offset(
                        x: game.movement.x * 35,
                        y: game.movement.y * 35
                    )
            )
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in

                        let x = value.translation.width / 55
                        let y = value.translation.height / 55

                        let magnitude = max(
                            1,
                            sqrt(x * x + y * y)
                        )

                        game.movement = CGPoint(
                            x: x / magnitude,
                            y: y / magnitude
                        )
                    }
                    .onEnded { _ in
                        game.movement = .zero
                    }
            )
    }

    func actionButton(
        _ title: String,
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {

            Text(title)
                .font(.caption.bold())
                .foregroundColor(.white)
                .padding(14)
                .background(.black.opacity(0.8))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(.cyan, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}
