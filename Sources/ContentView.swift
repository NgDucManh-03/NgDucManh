import SwiftUI

struct ContentView: View {
    @State private var angle = "65"
    @State private var distance = "10"
    @State private var height = "0"
    @State private var wind = "0"
    @State private var windDirection = 0
    @State private var adjustment = 0

    private let table30 = [14,20,24,28,32,35,39,42,44,47,50,53,55,58,60,63,65,67,68,72]
    private let table50 = [11,19,24,28,32,35,38,41,44,47,50,52,55,57,59,62,64,66,68,71]
    private let table65 = [13,20,26,31,37,41,44,48,53,56,58,61,64,67,70,73,76,79,82,85]

    private var result: Int? {
        guard let d = Double(distance.replacingOccurrences(of: ",", with: ".")),
              let a = Double(angle.replacingOccurrences(of: ",", with: ".")),
              let h = Double(height.replacingOccurrences(of: ",", with: ".")),
              let w = Double(wind.replacingOccurrences(of: ",", with: ".")),
              d >= 1, d <= 20, a >= 10, a <= 85, abs(w) <= 10 else { return nil }

        let referenceAngle = min(65, max(30, a))
        let baseForce = interpolatedForce(distance: d, angle: referenceAngle)
        let radians = Double.pi / 180
        let sineRatio = sin(2 * referenceAngle * radians) / sin(2 * a * radians)
        guard sineRatio > 0 else { return nil }
        let rise = d * tan(a * radians)
        guard h < rise else { return nil }
        let windCorrection = Double(windDirection) * w * 1.5
        let value = baseForce * sqrt(sineRatio) * sqrt(rise / (rise - h)) - windCorrection + Double(adjustment)
        return min(100, max(1, Int(value.rounded())))
    }

    private func interpolatedForce(distance: Double, angle: Double) -> Double {
        func sample(_ values: [Int]) -> Double {
            let clamped = min(20, max(1, distance))
            let low = Int(floor(clamped)) - 1
            let high = min(19, low + 1)
            let fraction = clamped - floor(clamped)
            return Double(values[low]) + Double(values[high] - values[low]) * fraction
        }

        let low = sample(table30)
        if angle <= 50 { return low + (sample(table50) - low) * (angle - 30) / 20 }
        return sample(table50) + (sample(table65) - sample(table50)) * (angle - 50) / 15
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Thong so luot ban") {
                    input("Goc", text: $angle, suffix: "deg")
                    input("Khoang cach", text: $distance, suffix: " o")
                    input("Do cao muc tieu", text: $height, suffix: " o")
                    input("Luc gio", text: $wind, suffix: "")
                    Picker("Huong gio", selection: $windDirection) {
                        Text("Lang").tag(0)
                        Text("Cung chieu").tag(1)
                        Text("Nguoc chieu").tag(-1)
                    }
                    Stepper("Bu thu cong: \(adjustment > 0 ? "+" : "")\(adjustment)", value: $adjustment, in: -20...20)
                }

                Section("Moc luc de xuat") {
                    if let result {
                        Text("\(result)")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundStyle(.blue)
                        Text("Giu nut ban va tu nha khi thanh luc dat moc nay.")
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Kiem tra lai cac gia tri da nhap.")
                            .foregroundStyle(.orange)
                    }
                }

                Section("Gioi han") {
                    Text("Ung dung chi tinh toan tu du lieu ban nhap. Ung dung khong doc man hinh, khong cham vao Gunny Mobi va khong tu ban.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Gio Nhanh")
        }
    }

    private func input(_ title: String, text: Binding<String>, suffix: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("", text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
            Text(suffix).foregroundStyle(.secondary)
        }
    }
}

