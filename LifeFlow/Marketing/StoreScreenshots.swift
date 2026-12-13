#if DEBUG
import FoundationModels
import SwiftData
import CoreLocation
import SwiftUI

// App Store screenshots, made from the app's real screens with sample data.
// Each page is drawn for one of the sizes App Store Connect asks for (see
// `StoreDevice`), around the app screen in that device's frame. The
// previews below are for designing; launch with `-StoreExport YES` to
// write every page in every size (see `StoreExport`).

/// The devices App Store Connect takes screenshots for.
enum StoreDevice: String, CaseIterable {
    /// 6.9" iPhone: 1320 × 2868.
    case iPhone
    /// 6.3" iPhone ("medium display"): 1206 × 2622.
    case iPhoneMedium
    /// iPhone Duo, folded: 1398 × 2034.
    case duoFolded
    /// iPhone Duo, unfolded: 2007 × 2853.
    case duoUnfolded
    /// 13" iPad: 2064 × 2752.
    case iPad

    /// The page in points; also the depicted device's screen.
    var size: CGSize {
        switch self {
        case .iPhone: CGSize(width: 440, height: 956)
        case .iPhoneMedium: CGSize(width: 402, height: 874)
        case .duoFolded: CGSize(width: 466, height: 678)
        case .duoUnfolded: CGSize(width: 669, height: 951)
        case .iPad: CGSize(width: 1032, height: 1376)
        }
    }

    var scale: CGFloat { self == .iPad ? 2 : 3 }

    /// iPhones with a Dynamic Island, where the callouts sit.
    var hasIsland: Bool { self == .iPhone || self == .iPhoneMedium }

    var folder: String {
        switch self {
        case .iPhone: "iPhone 6.9"
        case .iPhoneMedium: "iPhone 6.3"
        case .duoFolded: "iPhone Duo folded"
        case .duoUnfolded: "iPhone Duo unfolded"
        case .iPad: "iPad 13"
        }
    }

    var sizeClass: UserInterfaceSizeClass {
        switch self {
        case .iPhone, .iPhoneMedium, .duoFolded: .compact
        case .duoUnfolded, .iPad: .regular
        }
    }

    /// The screen's corner radius, as in the simulator's screen masks.
    var cornerRadius: CGFloat {
        switch self {
        case .iPhone, .iPhoneMedium: 62
        case .duoFolded: 59
        case .duoUnfolded: 56
        case .iPad: 20
        }
    }

    /// Each corner of the screen. Folded, the iPhone Duo's screen has
    /// tight corners along the spine, on the left.
    var cornerRadii: RectangleCornerRadii {
        if self == .duoFolded {
            return RectangleCornerRadii(topLeading: 8, bottomLeading: 8, bottomTrailing: 59, topTrailing: 59)
        }
        return RectangleCornerRadii(topLeading: cornerRadius, bottomLeading: cornerRadius, bottomTrailing: cornerRadius, topTrailing: cornerRadius)
    }

    /// Folded, the iPhone Duo's camera is a cutout in the top right corner,
    /// with the time and icons in a column under it. The app fills the
    /// screen and keeps its content clear of that column.
    var hasSideStatus: Bool { self == .duoFolded }

    /// What the app keeps clear of as it fills the screen, as its safe
    /// area: the status bar and home indicator, or the folded Duo's status
    /// column. Backgrounds still run under them, as on the device.
    var screenSafeArea: UIEdgeInsets {
        hasSideStatus
            ? UIEdgeInsets(top: 20, left: 0, bottom: 16, right: 64)
            : UIEdgeInsets(top: statusBarHeight, left: 0, bottom: homeIndicatorHeight, right: 0)
    }

    /// The strip at the bottom with the home indicator.
    var homeIndicatorHeight: CGFloat { 22 }

    var bezel: CGFloat {
        switch self {
        case .iPhone, .iPhoneMedium: 12
        case .duoFolded, .duoUnfolded: 12
        case .iPad: 22
        }
    }

    var statusBarHeight: CGFloat {
        switch self {
        case .iPhone, .iPhoneMedium: 62
        case .duoFolded, .duoUnfolded: 40
        case .iPad: 32
        }
    }

    /// Text on the page grows with it, from the iPhone's.
    var unit: CGFloat { min(size.width / 440, size.height / 956) }
}

extension EnvironmentValues {
    @Entry var storeDevice = StoreDevice.iPhone
}

private extension View {
    /// An approximation of `screenSafeArea` for screens drawn live, as in
    /// previews; exported screens get a real one from UIKit.
    func storeSafeArea(_ device: StoreDevice) -> some View {
        let insets = device.screenSafeArea
        return safeAreaPadding(EdgeInsets(top: insets.top, leading: insets.left, bottom: insets.bottom, trailing: insets.right))
    }
}

/// One App Store page: a headline over the brand gradient and the screen
/// in the device's frame.
struct StoreShot<Screen: View>: View {
    let headline: LocalizedStringKey
    let subheadline: LocalizedStringKey
    var callout: Callout?
    /// Behind the status bar and home indicator: the screen's own color.
    var screenBackground: Color = Color(uiColor: .systemBackground)
    @ViewBuilder let screen: Screen

    @Environment(\.storeDevice) private var device

    /// A pill that floats over the phone's edge, pointing out what's on
    /// screen. Only on iPhone: elsewhere the screen is laid out differently.
    struct Callout {
        let symbol: String
        let text: LocalizedStringKey
        var color: Color = .sky
        var edge: HorizontalEdge = .leading
        /// Its top, in points of the iPhone screen.
        var y: CGFloat
    }

    var body: some View {
        let unit = device.unit
        VStack(spacing: 24 * unit) {
            VStack(spacing: 10 * unit) {
                Text(headline)
                    .font(.system(size: 42 * unit, weight: .heavy, design: .rounded))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Text(subheadline)
                    .font(.system(size: 19 * unit, weight: .medium, design: .rounded))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 400 * unit)
                    .padding(.horizontal, 28 * unit)
            }
            .foregroundStyle(.white)
            .padding(.top, 52 * unit)

            GeometryReader { space in
                let outer = CGSize(
                    width: device.size.width + device.bezel * 2,
                    height: device.size.height + device.bezel * 2
                )
                let scale = min(space.size.height / outer.height, space.size.width * 0.86 / outer.width)
                DeviceFrame(device: device, background: screenBackground) {
                    screen
                }
                .scaleEffect(scale, anchor: .top)
                .frame(width: outer.width * scale, height: outer.height * scale, alignment: .top)
                .overlay(alignment: callout?.edge == .trailing ? .topTrailing : .topLeading) {
                    if let callout, device.hasIsland {
                        CalloutPill(callout: callout)
                            .offset(x: callout.edge == .trailing ? 22 : -22, y: (callout.y + device.bezel) * scale)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.bottom, 16 * unit)
        }
        .frame(width: device.size.width, height: device.size.height, alignment: .top)
        .background { StoreBackground() }
        .clipped()
        .environment(\.colorScheme, .light)
    }
}

/// The device at full size: the app screen with a status bar and home
/// indicator, under a black frame with a screen-shaped hole. The frame is
/// drawn on top, so nothing the screen draws shows past its corners.
private struct DeviceFrame<Screen: View>: View {
    let device: StoreDevice
    let background: Color
    @ViewBuilder let screen: Screen

    var body: some View {
        let outer = device.cornerRadii.grown(by: device.bezel)
        content
            .frame(width: device.size.width, height: device.size.height)
            .background(background)
            .padding(device.bezel)
            .overlay {
                Bezel(radii: device.cornerRadii, width: device.bezel)
                    .fill(.black, style: FillStyle(eoFill: true))
            }
            .overlay(alignment: .top) { camera }
            .overlay {
                UnevenRoundedRectangle(cornerRadii: outer, style: .continuous)
                    .strokeBorder(.white.opacity(0.3), lineWidth: 2)
            }
            .clipShape(UnevenRoundedRectangle(cornerRadii: outer, style: .continuous))
            .shadow(color: .black.opacity(0.35), radius: 30, y: 18)
    }

    /// The screen filling the display, with the status bar and home
    /// indicator over it (or, on the folded Duo, the status column), so its
    /// background runs behind them as on the device.
    @ViewBuilder private var content: some View {
        let screen = screen
            .environment(\.horizontalSizeClass, device.sizeClass)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        if device.hasSideStatus {
            screen
                .overlay(alignment: .topTrailing) { SideStatus() }
        } else {
            screen
                .overlay(alignment: .top) { StatusBar(device: device) }
                .overlay(alignment: .bottom) {
                    Capsule()
                        .fill(.black)
                        .frame(width: device == .iPad ? 300 : 140, height: 5)
                        .frame(height: device.homeIndicatorHeight)
                }
        }
    }

    /// The Dynamic Island on iPhone; a lens in the frame elsewhere. The
    /// folded Duo's camera is in its status column.
    @ViewBuilder private var camera: some View {
        if device.hasSideStatus {
            EmptyView()
        } else if device.hasIsland {
            Capsule()
                .fill(.black)
                .frame(width: 126, height: 37)
                .padding(.top, device.bezel + 11)
        } else {
            Circle()
                .fill(Color(white: 0.12))
                .frame(width: 8, height: 8)
                .padding(.top, (device.bezel - 8) / 2)
        }
    }
}

/// A rounded frame of `width` around a screen with `radii` corners;
/// filled even-odd, the screen is a hole.
private nonisolated struct Bezel: Shape {
    let radii: RectangleCornerRadii
    let width: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addPath(UnevenRoundedRectangle(cornerRadii: radii.grown(by: width), style: .continuous).path(in: rect))
        path.addPath(UnevenRoundedRectangle(cornerRadii: radii, style: .continuous).path(in: rect.insetBy(dx: width, dy: width)))
        return path
    }
}

private extension RectangleCornerRadii {
    /// The radii of a shape `amount` larger all round.
    nonisolated func grown(by amount: CGFloat) -> RectangleCornerRadii {
        RectangleCornerRadii(
            topLeading: topLeading + amount,
            bottomLeading: bottomLeading + amount,
            bottomTrailing: bottomTrailing + amount,
            topTrailing: topTrailing + amount
        )
    }
}

/// The folded iPhone Duo's camera cutout in the top right corner, with
/// the time and icons stacked under it, as the device shows them.
private struct SideStatus: View {
    var body: some View {
        VStack(spacing: 8) {
            Circle()
                .fill(.black)
                .frame(width: 37, height: 37)
            Text("9:41")
                .font(.system(size: 15, weight: .semibold))
                .padding(.top, 4)
            Image(systemName: "wifi")
                .font(.system(size: 15, weight: .semibold))
            Image(systemName: "battery.100percent")
                .font(.system(size: 19))
        }
        .foregroundStyle(.black)
        .frame(width: 60)
        // The cutout's center sits 49 points from the right and 48 down.
        .padding(.top, 29.5)
        .padding(.trailing, 19)
        .allowsHitTesting(false)
    }
}

/// LifeFlow's sky indigo, deepening toward the bottom, with soft light
/// behind the headline and a sunset glow.
private struct StoreBackground: View {
    var body: some View {
        GeometryReader { space in
            let width = space.size.width
            LinearGradient(
                colors: [Color.sky.mix(with: .app, by: 0.35), Color.sky.mix(with: .black, by: 0.35)],
                startPoint: .top,
                endPoint: .bottom
            )
            .overlay(alignment: .topTrailing) {
                Circle()
                    .fill(.white.opacity(0.18))
                    .frame(width: width * 0.73)
                    .blur(radius: width * 0.16)
                    .offset(x: width * 0.25, y: -width * 0.2)
            }
            .overlay(alignment: .leading) {
                Circle()
                    .fill(Color.sunset.opacity(0.45))
                    .frame(width: width * 0.68)
                    .blur(radius: width * 0.2)
                    .offset(x: -width * 0.34, y: width * 0.27)
            }
        }
    }
}

private struct CalloutPill<Screen: View>: View {
    let callout: StoreShot<Screen>.Callout

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: callout.symbol)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(callout.color, in: .circle)
            Text(callout.text)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
        }
        .padding(.leading, 8)
        .padding(.trailing, 18)
        .padding(.vertical, 8)
        .background(.white, in: .capsule)
        .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
    }
}

/// 9:41, like Apple's own screenshots. On iPhone the time and icons sit
/// either side of the Dynamic Island, centered on it.
private struct StatusBar: View {
    let device: StoreDevice

    var body: some View {
        let isPhone = device.hasIsland
        HStack(spacing: 0) {
            Text(device == .iPad ? "9:41  Tue Jan 9" : "9:41")
                .font(.system(size: isPhone ? 17 : 15, weight: .semibold))
                .frame(maxWidth: .infinity, alignment: isPhone ? .center : .leading)
            if isPhone {
                // The Dynamic Island, drawn by the frame.
                Color.clear.frame(width: 126)
            } else {
                Spacer()
            }
            HStack(spacing: 6) {
                Image(systemName: "cellularbars")
                Image(systemName: "wifi")
                Image(systemName: "battery.100percent")
                    .font(.system(size: isPhone ? 22 : 19))
            }
            .font(.system(size: isPhone ? 15 : 13, weight: .semibold))
            .frame(maxWidth: .infinity, alignment: isPhone ? .center : .trailing)
        }
        .foregroundStyle(.black)
        .padding(.horizontal, isPhone ? 10 : 24)
        // Centered on the island (11 points down, 37 tall), or on the bar.
        .frame(height: isPhone ? 37 : device.statusBarHeight)
        .padding(.top, isPhone ? 11 : 0)
        .frame(height: device.statusBarHeight, alignment: .top)
        .allowsHitTesting(false)
    }
}

// MARK: - Sample data
// MARK: - Sample data

/// `DemoData`'s goals, with illustrations in place of photos.
@MainActor
enum StoreSample {
    /// With `-StoreRealData YES`, the export draws the goals in this
    /// simulator's iCloud account instead of `DemoData`'s. Nothing is written
    /// to that store.
    static var usesRealData: Bool { UserDefaults.standard.bool(forKey: "StoreRealData") }

    /// The app's own store, set by `StoreExportScreen` for real data.
    static var realContainer: ModelContainer?

    static func container() -> ModelContainer {
        if let realContainer { return realContainer }
        let schema = Schema([
            CareerGoal.self,
            FinancialGoal.self,
            GoodGoal.self,
            PlaceGoal.self,
            SkillGoal.self,
            LifeGoal.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        let container: ModelContainer
        do {
            container = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Couldn't make the sample store: \(error)")
        }
        let context = container.mainContext
        DemoData.seed(into: context)
        for place in (try? context.fetch(FetchDescriptor<PlaceGoal>())) ?? [] {
            place.image = StoreArt(placeName: place.name)?.jpeg
        }
        for good in (try? context.fetch(FetchDescriptor<GoodGoal>())) ?? [] {
            good.image = StoreArt(goodName: good.name)?.jpeg
        }
        for skill in (try? context.fetch(FetchDescriptor<SkillGoal>())) ?? [] {
            skill.image = StoreArt(skillName: skill.name)?.jpeg
        }
        try? context.save()
        return container
    }

    /// The goals, soonest first, as the Life Goals tab lists them.
    static func goals(in container: ModelContainer) -> [LifeGoal] {
        let goals = (try? container.mainContext.fetch(FetchDescriptor<LifeGoal>())) ?? []
        return goals.sorted { $0.startDate < $1.startDate }
    }

    /// The goal the detail pages show: Santorini in the sample data,
    /// Germany in the real account, or else the soonest.
    static func featuredGoal(in container: ModelContainer) -> LifeGoal? {
        let featured = usesRealData ? "Germany" : "Santorini"
        return goals(in: container).first { $0.place?.name.hasPrefix(featured) == true } ?? goals(in: container).first
    }

    /// The mind map's goal: in the real account Andorra, whose money, goods
    /// and skill fill the map; the featured goal otherwise.
    static func mindMapGoal(in container: ModelContainer) -> LifeGoal? {
        guard usesRealData else { return nil }
        return goals(in: container).first { $0.place?.name.hasPrefix("Andorra") == true }
    }

    /// The AI pages' content, written for the featured goal: generating it
    /// on the simulator is slow and differs each run.
    static var shownInsights: LifeGoalInsights { usesRealData ? germanyInsights : insights }
    static var shownItinerary: Itinerary { usesRealData ? germanyItinerary : itinerary }
    static var itineraryTitle: String { usesRealData ? "Germany" : "Santorini, Greece" }
    static var itineraryCoordinates: CLLocationCoordinate2D {
        usesRealData
            ? .init(latitude: 48.1374, longitude: 11.5755)
            : .init(latitude: 36.4618, longitude: 25.3753)
    }

    static let germanyInsights = LifeGoalInsights(
        overallScore: 84,
        summary: "A focused plan: the lead role funds the move, and your savings cover settling in Munich.",
        dimensionScores: DimensionScores(
            careerFit: 88,
            locationFit: 90,
            financialFit: 85,
            assetAffordability: 92,
            skillReadiness: 64
        ),
        findings: [
            Finding(dimension: .financial, severity: .strength, message: "$15,000 a month and $20,000 in savings comfortably cover a first year in Munich."),
            Finding(dimension: .career, severity: .strength, message: "Lead Mobile Engineer builds on your Flutter and native work; security and AI skills are in demand in Munich."),
            Finding(dimension: .skills, severity: .concern, message: "Learn German is due the same month as the move; start lessons now to hold a conversation when you arrive."),
            Finding(dimension: .location, severity: .neutral, message: "Stuttgart is two hours from Munich by train, an easy weekend visit.")
        ],
        assetTimelines: [],
        conflicts: [],
        missingGoals: ["A German residence permit", "An apartment in Munich"],
        recommendations: [
            "Start German lessons this month, three times a week.",
            "Ask about relocation support with your offer.",
            "Keep three months of rent in savings when you move."
        ],
        assumptions: []
    )

    static let germanyItinerary = Itinerary(
        title: "Munich and Stuttgart",
        description: "Old town squares, beer gardens and a day of cars and castles in Stuttgart.",
        days: [
            DayPlan(
                title: "Munich's old town",
                subtitle: "Marienplatz, markets and the English Garden",
                destination: "Marienplatz, Munich",
                activities: [
                    Activity(type: .hotel, title: "Check in near Marienplatz", description: "Stay a short walk from the New Town Hall and the U-Bahn."),
                    Activity(type: .sightseeing, title: "The Glockenspiel at noon", description: "Watch the figures dance on the New Town Hall's tower."),
                    Activity(type: .foodAndDining, title: "Lunch at the Viktualienmarkt", description: "Pretzels, Weisswurst and local cheese at the open-air market.")
                ]
            ),
            DayPlan(
                title: "A day in Stuttgart",
                subtitle: "Museums, palaces and vineyard views",
                destination: "Schlossplatz, Stuttgart",
                activities: [
                    Activity(type: .museums, title: "Mercedes-Benz Museum", description: "130 years of cars, from the first motorcar to today."),
                    Activity(type: .outdoors, title: "Schlossplatz and the palace gardens", description: "Walk from the New Palace up to the vineyards above the city.")
                ]
            )
        ]
    )

    static let insights = LifeGoalInsights(
        overallScore: 82,
        summary: "A realistic plan: the design lead role funds the trip, and the camera fits the budget well before you go.",
        dimensionScores: DimensionScores(
            careerFit: 86,
            locationFit: 91,
            financialFit: 78,
            assetAffordability: 88,
            skillReadiness: 67
        ),
        findings: [
            Finding(dimension: .financial, severity: .strength, message: "$18,000 in savings covers two weeks in Oia with room to spare."),
            Finding(dimension: .career, severity: .strength, message: "Product Design Lead at Aegean Labs builds on the design system you already own."),
            Finding(dimension: .skills, severity: .concern, message: "Travel Photography is due three months after the trip; start the course sooner to use it in Santorini."),
            Finding(dimension: .assets, severity: .neutral, message: "The Mirrorless Camera arrives eight months out, in time to practice before you leave.")
        ],
        assetTimelines: [
            AssetTimeline(assetName: "Mirrorless Camera", estimatedYears: 1, reasoning: "About 5% of a year's savings at your planned income.")
        ],
        conflicts: [],
        missingGoals: ["A conversational Greek course", "A travel emergency fund"],
        recommendations: [
            "Book Oia stays for late September, after peak season.",
            "Move the photography course before the trip.",
            "Set aside $500 a month for the trip from now on."
        ],
        assumptions: []
    )

    static let itinerary = Itinerary(
        title: "Sunsets of Santorini",
        description: "Three slow days of caldera views, island food and the best sunset in the Aegean.",
        days: [
            DayPlan(
                title: "Oia at golden hour",
                subtitle: "Whitewashed lanes and the famous sunset",
                destination: "Oia, Santorini",
                activities: [
                    Activity(type: .hotel, title: "Check in to a cave suite", description: "Settle in above the caldera with a view of the volcano."),
                    Activity(type: .sightseeing, title: "Walk to the castle ruins", description: "Find a spot early for the sunset everyone comes for."),
                    Activity(type: .foodAndDining, title: "Dinner in Ammoudi Bay", description: "Grilled octopus by the water, down 300 steps from Oia.")
                ]
            ),
            DayPlan(
                title: "Fira and the volcano",
                subtitle: "Cliffside streets and a boat to the crater",
                destination: "Fira, Santorini",
                activities: [
                    Activity(type: .museums, title: "Museum of Prehistoric Thera", description: "Frescoes and pottery from the island's Bronze Age."),
                    Activity(type: .outdoors, title: "Boat to Nea Kameni", description: "Hike the volcano, then swim in the hot springs.")
                ]
            )
        ]
    )
}

/// Made-up illustrations for the sample goals: no photos to license.
private struct StoreArt {
    let sky: [Color]
    let sun: Color
    let ground: Color
    let symbols: [(name: String, size: CGFloat, x: CGFloat, color: Color)]

    init?(placeName: String) {
        if placeName.hasPrefix("Tokyo") {
            self.init(
                sky: [Color(red: 0.16, green: 0.13, blue: 0.38), Color(red: 0.85, green: 0.38, blue: 0.55), Color(red: 1, green: 0.68, blue: 0.45)],
                sun: Color(red: 1, green: 0.85, blue: 0.75),
                ground: Color(red: 0.12, green: 0.1, blue: 0.25),
                symbols: [
                    ("building.2.fill", 220, -250, Color(red: 0.12, green: 0.1, blue: 0.25)),
                    ("building.fill", 300, -60, Color(red: 0.15, green: 0.12, blue: 0.3)),
                    ("building.2.fill", 260, 150, Color(red: 0.12, green: 0.1, blue: 0.25)),
                    ("building.fill", 200, 320, Color(red: 0.16, green: 0.13, blue: 0.32))
                ]
            )
        } else if placeName.hasPrefix("Santorini") {
            self.init(
                sky: [Color(red: 0.35, green: 0.62, blue: 0.95), Color(red: 0.7, green: 0.85, blue: 1)],
                sun: Color(red: 1, green: 0.93, blue: 0.6),
                ground: Color(red: 0.1, green: 0.38, blue: 0.75),
                symbols: [
                    ("house.fill", 170, -230, .white),
                    ("building.columns.fill", 200, -30, .white),
                    ("house.fill", 150, 170, .white),
                    ("sailboat.fill", 90, 320, .white)
                ]
            )
        } else if placeName.hasPrefix("Ericeira") {
            self.init(
                sky: [Color(red: 1, green: 0.62, blue: 0.42), Color(red: 1, green: 0.8, blue: 0.6), Color(red: 0.55, green: 0.8, blue: 0.9)],
                sun: Color(red: 1, green: 0.95, blue: 0.8),
                ground: Color(red: 0.05, green: 0.45, blue: 0.6),
                symbols: [
                    ("water.waves", 260, -200, Color(red: 0.75, green: 0.95, blue: 1)),
                    ("figure.surfing", 200, 60, Color(red: 0.1, green: 0.2, blue: 0.3)),
                    ("water.waves", 200, 290, Color(red: 0.75, green: 0.95, blue: 1))
                ]
            )
        } else {
            return nil
        }
    }

    init?(goodName: String) {
        switch goodName {
        case "Classic Convertible": self.init(single: "car.side.fill", sky: [Color(red: 1, green: 0.55, blue: 0.4), Color(red: 1, green: 0.82, blue: 0.55)], color: Color(red: 0.7, green: 0.1, blue: 0.15))
        case "Home by the Coast": self.init(single: "house.lodge.fill", sky: [Color(red: 0.45, green: 0.75, blue: 0.95), Color(red: 0.85, green: 0.95, blue: 1)], color: Color(red: 0.95, green: 0.97, blue: 1))
        case "Mirrorless Camera": self.init(single: "camera.fill", sky: [Color(red: 0.2, green: 0.55, blue: 0.6), Color(red: 0.55, green: 0.85, blue: 0.8)], color: .white)
        default: return nil
        }
    }

    init?(skillName: String) {
        switch skillName {
        case "Surfing": self.init(placeName: "Ericeira")
        case "Acoustic Guitar": self.init(single: "guitars.fill", sky: [Color(red: 0.5, green: 0.28, blue: 0.2), Color(red: 0.9, green: 0.62, blue: 0.4)], color: Color(red: 1, green: 0.93, blue: 0.82))
        case "Travel Photography": self.init(goodName: "Mirrorless Camera")
        default: return nil
        }
    }

    init(sky: [Color], sun: Color, ground: Color, symbols: [(name: String, size: CGFloat, x: CGFloat, color: Color)]) {
        self.sky = sky
        self.sun = sun
        self.ground = ground
        self.symbols = symbols
    }

    /// One object standing on the ground.
    private init(single symbol: String, sky: [Color], color: Color) {
        self.init(
            sky: sky,
            sun: .white.opacity(0.8),
            ground: sky[0].mix(with: .black, by: 0.25),
            symbols: [(symbol, 300, 0, color)]
        )
    }

    var jpeg: Data? {
        let renderer = ImageRenderer(content: StoreArtView(art: self))
        renderer.scale = 1
        return renderer.uiImage?.jpegData(compressionQuality: 0.9)
    }
}

private struct StoreArtView: View {
    let art: StoreArt

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: art.sky, startPoint: .top, endPoint: .bottom)
            Circle()
                .fill(art.sun)
                .frame(width: 220)
                .blur(radius: 6)
                .offset(x: 200, y: -330)
            Rectangle()
                .fill(art.ground)
                .frame(height: 150)
            ForEach(art.symbols.indices, id: \.self) { index in
                let symbol = art.symbols[index]
                Image(systemName: symbol.name)
                    .font(.system(size: symbol.size))
                    .foregroundStyle(symbol.color)
                    .shadow(color: .black.opacity(0.2), radius: 10, y: 6)
                    .offset(x: symbol.x, y: -110)
            }
        }
        .frame(width: 900, height: 640)
        .clipped()
    }
}

// MARK: - Pages

/// The App Store pages, in order. Launch with `-StoreShot 1` (to 6) to show
/// one full screen as an iPhone page.
enum StorePage: Int, CaseIterable {
    case lifeGoals = 1, details, mindMap, places, insights, itinerary

    /// The page given with `-StoreShot`, if any.
    static var launched: StorePage? {
        StorePage(rawValue: UserDefaults.standard.integer(forKey: "StoreShot"))
    }

    /// The page with the screen drawn live (for previews), or with
    /// `snapshot`, the screen drawn on its own at the device's size.
    /// Screens that read their place in the window (like a goal's parallax
    /// header) are only right in a snapshot.
    @MainActor func makeView(for device: StoreDevice = .iPhone, snapshot: UIImage? = nil) -> AnyView {
        // A snapshot drawn taller than the screen (see `extraHeight`) is
        // cut off at the bottom.
        let appScreen = snapshot.map {
            AnyView(
                Image(uiImage: $0)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .clipped()
            )
        } ?? AnyView(screen(in: StoreSample.container(), for: device).storeSafeArea(device))
        let shot = StoreShot(
            headline: headline,
            subheadline: subheadline(for: device),
            callout: callout
        ) {
            appScreen
        }
        return AnyView(shot.environment(\.storeDevice, device))
    }

    /// Points the screen is drawn taller than the device's, so a line of
    /// text doesn't end right at the bottom edge, cut in half.
    func extraHeight(for device: StoreDevice) -> CGFloat {
        self == .details && device == .duoUnfolded ? 40 : 0
    }

    var headline: LocalizedStringKey {
        switch self {
        case .lifeGoals: "Design the life\nyou want"
        case .details: "See your future\ncome together"
        case .mindMap: "Map out\nevery dream"
        case .places: "Dream it.\nDate it."
        case .insights: "Check your plan\nwith AI"
        case .itinerary: "Plan the trip\nbefore you go"
        }
    }

    func subheadline(for device: StoreDevice) -> LocalizedStringKey {
        switch self {
        case .lifeGoals: "Link places, career, money and skills into Life Goals."
        case .details: "Every part of a goal on one page, from first step to last."
        case .mindMap: "See how all your goals connect, in one mind map."
        case .places: "Give every place, role, skill and purchase a target date."
        case .insights: device == .iPad
            ? "On-device AI scores how well your goals fit together, privately on your iPad."
            : "On-device AI scores how well your goals fit together, privately on your iPhone."
        case .itinerary: "Get a day-by-day itinerary for any place on your list."
        }
    }

    var callout: StoreShot<AnyView>.Callout? {
        switch self {
        case .insights: .init(symbol: "lock.fill", text: "Private, on-device AI", y: 560)
        case .places: .init(symbol: "calendar", text: "Target dates", color: .places, edge: .trailing, y: 300)
        case .lifeGoals, .details, .mindMap, .itinerary: nil
        }
    }

    /// The app screen alone, with sample data from `container`.
    @MainActor func screen(in container: ModelContainer, for device: StoreDevice = .iPhone) -> AnyView {
        let goal = StoreSample.featuredGoal(in: container)
        let view: AnyView
        switch self {
        case .lifeGoals:
            // No first-launch tutorials or promos over the tabs.
            for key in ["showTutorial", "showPremiumTutorial", "showClearFlowPromo", "dueDateReminders"] {
                UserDefaults.standard.set(false, forKey: key)
            }
            view = AnyView(HomeScreen())

        case .details:
            view = AnyView(NavigationStack {
                if let goal {
                    LifeGoalDetailsScreen(goal: goal, onEdit: {})
                }
            })

        case .mindMap:
            // Zoomed out to fit the branches, with the goods opened.
            let scale: CGFloat = switch device {
            case .iPhone, .iPhoneMedium, .duoFolded: 0.6
            case .duoUnfolded: 0.75
            case .iPad: 1
            }
            view = AnyView(NavigationStack {
                if let goal = StoreSample.mindMapGoal(in: container) ?? goal {
                    LifeGoalMindMapScreen(goal: goal, scale: scale, expanded: [.goods])
                }
            })

        case .places:
            view = AnyView(PlacesSample())

        case .insights:
            view = AnyView(Group {
                if let goal {
                    LifeGoalInsightsSheet(goal: goal, sample: StoreSample.shownInsights)
                        // On iPad the app shows it as a form sheet; drawn
                        // full screen here, it keeps to a reading width.
                        .readableScrollContent()
                }
            })

        case .itinerary:
            view = AnyView(NavigationStack {
                ItineraryView(
                    placeCoordinates: StoreSample.itineraryCoordinates,
                    itinerary: StoreSample.shownItinerary.asPartiallyGenerated()
                )
                .readableScrollContent()
                .navigationTitle(StoreSample.itineraryTitle)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button(role: .close) {}
                    }
                }
            })
        }
        return AnyView(
            view
                .modelContainer(container)
                .environment(AppViewModel(localAuthService: .init()))
                // US dollars and dates, whatever the simulator's region.
                .environment(\.locale, Locale(identifier: "en_US"))
        )
    }
}

/// The Places timeline, as the Micro Goals tab opens it.
private struct PlacesSample: View {
    @Namespace private var animation

    var body: some View {
        NavigationStack {
            PlacesGoalsScreen(animation: animation) { _ in }
                .readableScrollContent(maxWidth: 1100)
        }
    }
}

// MARK: - Banners

/// The product page's landscape artwork: the header at its top, and the
/// image shown in search results instead of the first screenshots.
enum StoreBanner: String, CaseIterable {
    /// 3840 × 1646.
    case header
    /// 3840 × 2560.
    case searchResults

    /// In points, drawn at 2×.
    var size: CGSize {
        switch self {
        case .header: CGSize(width: 1920, height: 823)
        case .searchResults: CGSize(width: 1920, height: 1280)
        }
    }

    var fileName: String {
        switch self {
        case .header: "Header 3840x1646.png"
        case .searchResults: "Search Results 3840x2560.png"
        }
    }

    /// The three iPhone screens it shows, live or from snapshots.
    static let pages: [StorePage] = [.details, .lifeGoals, .insights]

    @MainActor func makeView(snapshots: [StorePage: UIImage] = [:]) -> AnyView {
        let screens = Self.pages.map { page -> AnyView in
            if let image = snapshots[page] {
                AnyView(Image(uiImage: image).resizable())
            } else {
                AnyView(page.screen(in: StoreSample.container()).storeSafeArea(.iPhone))
            }
        }
        return AnyView(StoreBannerView(banner: self, left: screens[0], center: screens[1], right: screens[2]))
    }
}

/// The name and headline on the left; three screens fanned out on the right.
private struct StoreBannerView: View {
    let banner: StoreBanner
    let left: AnyView
    let center: AnyView
    let right: AnyView

    // Each phone at full size, frame included.
    private let phoneSize = CGSize(
        width: StoreDevice.iPhone.size.width + StoreDevice.iPhone.bezel * 2,
        height: StoreDevice.iPhone.size.height + StoreDevice.iPhone.bezel * 2
    )

    var body: some View {
        let size = banner.size
        Group {
            if banner == .header {
                header(size)
            } else {
                searchResults(size)
            }
        }
        .frame(width: size.width, height: size.height)
        .background { StoreBackground() }
        .clipped()
        .environment(\.colorScheme, .light)
    }

    private var name: some View {
        Label {
            Text("LifeFlow")
        } icon: {
            Image("LifeFlow")
                .resizable()
                .scaledToFit()
                .frame(width: 56, height: 56)
                .clipShape(.rect(cornerRadius: 13, style: .continuous))
        }
        .font(.system(size: 40, weight: .bold, design: .rounded))
        .foregroundStyle(.white.opacity(0.9))
    }

    /// Wide and short: the words on the left, the phones on the right.
    private func header(_ size: CGSize) -> some View {
        let centerScale = 0.76 * size.height / phoneSize.height
        let sideScale = centerScale * 0.84
        return HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 18) {
                name
                Text("Design the life\nyou want")
                    .font(.system(size: 92, weight: .heavy, design: .rounded))
                    .fixedSize(horizontal: false, vertical: true)
                Text("Turn places, career, money and skills into Life Goals, with private, on-device AI to check your plan.")
                    .font(.system(size: 32, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(.white)
            .frame(width: size.width * 0.42, alignment: .leading)
            .padding(.leading, size.width * 0.07)

            Spacer(minLength: 0)

            HStack(alignment: .center, spacing: size.width * 0.02) {
                phone(left, scale: sideScale)
                    .offset(y: size.height * 0.06)
                phone(center, scale: centerScale)
                phone(right, scale: sideScale)
                    .offset(y: size.height * 0.06)
            }
            .padding(.trailing, size.width * 0.05)
        }
    }

    /// 3:2: the words across the top, three phones in a row running off
    /// the bottom edge.
    private func searchResults(_ size: CGSize) -> some View {
        let scale = 0.84 * size.height / phoneSize.height
        return VStack(spacing: 22) {
            Text("Design the life you want")
                .font(.system(size: 96, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .padding(.top, 64)
            Text("Places, career, money and skills, linked into Life Goals.")
                .font(.system(size: 36, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.85))
            HStack(alignment: .top, spacing: size.width * 0.04) {
                phone(left, scale: scale)
                    .padding(.top, 50)
                phone(center, scale: scale)
                phone(right, scale: scale)
                    .padding(.top, 50)
            }
            .padding(.top, 30)
        }
        // Runs off the bottom edge, so it's pinned to the top.
        .frame(width: size.width, height: size.height, alignment: .top)
    }

    private func phone(_ screen: AnyView, scale: CGFloat) -> some View {
        let device = StoreDevice.iPhone
        return DeviceFrame(device: device, background: Color(uiColor: .systemBackground)) { screen }
            .scaleEffect(scale)
            .frame(width: (device.size.width + device.bezel * 2) * scale, height: (device.size.height + device.bezel * 2) * scale)
    }
}

// MARK: - Export

/// A page filling the screen, without the system's status bar and home
/// indicator: the page draws its own phone.
struct StorePageScreen: View {
    @State private var page: AnyView

    init(page: StorePage) {
        _page = State(initialValue: page.makeView())
    }

    var body: some View {
        page
            .ignoresSafeArea()
            .statusBarHidden()
            .persistentSystemOverlays(.hidden)
    }
}

/// Writes every page for every device to the app's Documents folder, in
/// `StoreScreenshots/<device>/<page>.png`, at the exact pixel size App
/// Store Connect asks for. Each app screen is first drawn in its own
/// window of the device's screen size, then placed in the page, which is
/// drawn in a window of the page's size, so sizes bigger than the
/// simulator's screen come out right too. Launch with `-StoreExport YES`,
/// wait for "Store screenshots written" in the console, then copy the
/// folder out of `xcrun simctl get_app_container booted <bundle id> data`.
@MainActor
enum StoreExport {
    static var isRequested: Bool { UserDefaults.standard.bool(forKey: "StoreExport") }

    static func run() async {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
        let root = URL.documentsDirectory.appending(path: "StoreScreenshots")
        try? FileManager.default.removeItem(at: root)
        var phoneSnapshots: [StorePage: UIImage] = [:]
        // `-StoreDevice duoFolded` (or another case) writes only that size,
        // without the banners.
        let only = UserDefaults.standard.string(forKey: "StoreDevice").flatMap(StoreDevice.init(rawValue:))
        for device in StoreDevice.allCases where only == nil || only == device {
            let folder = root.appending(path: device.folder)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            // The whole screen, keeping clear of the bars drawn over it.
            let screenSize = device.size
            // On a folded iPhone Duo the screens are drawn by the system as
            // on the device: tab bar and toolbars in the vertical bar on the
            // trailing edge. Elsewhere that bar is imitated with a safe area.
            var usesSystemBars = false
            if #available(iOS 27.1, *) {
                usesSystemBars = device.hasSideStatus
                    && scene.traitCollection.verticalBarEdge != .unspecified
                    && scene.effectiveGeometry.coordinateSpace.bounds.size == device.size
            }
            for page in StorePage.allCases {
                var drawnSize = screenSize
                drawnSize.height += page.extraHeight(for: device)
                let snapshot = await render(
                    page.screen(in: StoreSample.container(), for: device),
                    size: drawnSize,
                    scale: device.scale,
                    sizeClass: device.sizeClass,
                    // Map tiles take longer.
                    settle: .seconds(page == .itinerary ? 15 : 4),
                    safeArea: usesSystemBars ? .zero : device.screenSafeArea,
                    in: scene
                )
                if device == .iPhone { phoneSnapshots[page] = snapshot }
                let image = await render(
                    page.makeView(for: device, snapshot: snapshot),
                    size: device.size,
                    scale: device.scale,
                    sizeClass: device.sizeClass,
                    settle: .seconds(1),
                    in: scene
                )
                try? image.pngData()?.write(to: folder.appending(path: "\(page.rawValue).png"))
            }
        }
        for banner in StoreBanner.allCases where only == nil {
            let image = await render(
                banner.makeView(snapshots: phoneSnapshots),
                size: banner.size,
                scale: 2,
                sizeClass: .compact,
                settle: .seconds(1),
                in: scene
            )
            try? image.pngData()?.write(to: root.appending(path: banner.fileName))
        }
        print("Store screenshots written to \(root.path())")
    }

    /// Waits for iCloud to bring in the goals: until there are some and the
    /// count has held for 15 seconds, or two minutes have passed. Then lists
    /// them in the console.
    static func waitForSync(in context: ModelContext) async {
        var lastCount = -1
        var stableSince = ContinuousClock.now
        let deadline = ContinuousClock.now + .seconds(120)
        while ContinuousClock.now < deadline {
            let count = (try? context.fetchCount(FetchDescriptor<LifeGoal>())) ?? 0
            if count != lastCount {
                lastCount = count
                stableSince = .now
            } else if count > 0, ContinuousClock.now - stableSince > .seconds(15) {
                break
            }
            try? await Task.sleep(for: .seconds(2))
        }
        for goal in StoreSample.goals(in: context.container) {
            print("Store goal:", [
                goal.place.map { "place \($0.name) (\($0.mapsAddress ?? "-"), image: \($0.image != nil))" },
                goal.career.map { "career \($0.title) at \($0.companyName)" },
                goal.financial.map { "income \($0.income) \($0.incomeFrequency), savings \($0.savings), investments \($0.investments)" },
                "goods \(goal.notNullGoods.map { "\($0.name) \($0.price)" })",
                "skills \(goal.notNullSkills.map(\.name))",
                "\(goal.startDate.formatted(date: .abbreviated, time: .omitted)) – \(goal.endDate.formatted(date: .abbreviated, time: .omitted))"
            ].compactMap { $0 }.joined(separator: "; "))
        }
    }

    /// Draws `view` in a window of `size`.
    private static func render(
        _ view: AnyView,
        size: CGSize,
        scale: CGFloat,
        sizeClass: UserInterfaceSizeClass,
        settle: Duration = .seconds(4),
        safeArea: UIEdgeInsets? = nil,
        in scene: UIWindowScene
    ) async -> UIImage {
        let controller = UIHostingController(rootView: safeArea == nil ? AnyView(view.ignoresSafeArea()) : view)
        if safeArea == nil {
            controller.safeAreaRegions = []
        }
        controller.traitOverrides.horizontalSizeClass = sizeClass == .regular ? .regular : .compact
        controller.traitOverrides.userInterfaceStyle = .light
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(origin: .zero, size: size)
        window.rootViewController = controller
        window.makeKeyAndVisible()
        if let safeArea, safeArea != .zero {
            // A real safe area, so navigation bars and toolbars keep clear
            // of the bars drawn over the screen too: the one asked for, less
            // what the simulator's own screen already insets. `.zero` keeps
            // the system's safe area and bars, on a window the size of the
            // scene.
            window.layoutIfNeeded()
            let system = controller.view.safeAreaInsets
            controller.additionalSafeAreaInsets = UIEdgeInsets(
                top: safeArea.top - system.top,
                left: safeArea.left - system.left,
                bottom: safeArea.bottom - system.bottom,
                right: safeArea.right - system.right
            )
        }
        // Lets queries load and the screen settle.
        try? await Task.sleep(for: settle)
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: false)
        }
        window.isHidden = true
        return image
    }
}

/// Shown while `StoreExport` runs.
struct StoreExportScreen: View {
    @Environment(\.modelContext) private var modelContext
    @State private var isDone = false

    var body: some View {
        Text(isDone ? "Store screenshots written" : "Writing store screenshots…")
            .task {
                if StoreSample.usesRealData {
                    StoreSample.realContainer = modelContext.container
                    await StoreExport.waitForSync(in: modelContext)
                }
                await StoreExport.run()
                isDone = true
            }
    }
}

#Preview("Header", traits: .fixedLayout(width: 1920, height: 823)) { StoreBanner.header.makeView() }
#Preview("Search results", traits: .fixedLayout(width: 1920, height: 1280)) { StoreBanner.searchResults.makeView() }
#Preview("1 Life Goals", traits: .fixedLayout(width: 440, height: 956)) { StorePage.lifeGoals.makeView() }
#Preview("2 Details", traits: .fixedLayout(width: 440, height: 956)) { StorePage.details.makeView() }
#Preview("3 Mind map", traits: .fixedLayout(width: 440, height: 956)) { StorePage.mindMap.makeView() }
#Preview("4 Places", traits: .fixedLayout(width: 440, height: 956)) { StorePage.places.makeView() }
#Preview("5 Insights", traits: .fixedLayout(width: 440, height: 956)) { StorePage.insights.makeView() }
#Preview("6 Itinerary", traits: .fixedLayout(width: 440, height: 956)) { StorePage.itinerary.makeView() }
#Preview("Life Goals, Duo unfolded", traits: .fixedLayout(width: 669, height: 951)) { StorePage.lifeGoals.makeView(for: .duoUnfolded) }
#Preview("Life Goals, iPad", traits: .fixedLayout(width: 1032, height: 1376)) { StorePage.lifeGoals.makeView(for: .iPad) }
#endif
