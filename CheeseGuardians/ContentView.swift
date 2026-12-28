import SwiftUI
import Combine
import Foundation

private let ink = Color(red: 0.045, green: 0.14, blue: 0.17)
private let panel = Color(red: 0.085, green: 0.23, blue: 0.25)
private let mint = Color(red: 0.40, green: 0.85, blue: 0.71)
private let gold = Color(red: 1, green: 0.77, blue: 0.31)

@MainActor
final class RefugeModel: ObservableObject {
    @Published private(set) var catalog: GameCatalog?
    @Published private(set) var profile: PlayerProfile?
    @Published private(set) var problem: String?
    @Published private(set) var notice: String?
    private var store: ProfileStore?

    static func resource(_ name: String, bundle: Bundle = .main) throws -> Data {
        let path = name as NSString
        let stem = path.deletingPathExtension
        let ext = path.pathExtension
        for directory in ["Resources/Data", "Data", nil] as [String?] {
            if let url = bundle.url(forResource: stem, withExtension: ext, subdirectory: directory) {
                return try Data(contentsOf: url)
            }
        }
        throw CatalogError.invalid("No se encuentra \(name) en la aplicación.")
    }

    init() {
        do {
            let loaded = try GameCatalog(read: { try Self.resource($0) })
            guard GeneratedGameIndex.speciesIDs == loaded.city.animals.map(\.id).sorted(),
                  GeneratedGameIndex.guardianIDs == loaded.guardians.map(\.id),
                  GeneratedGameIndex.waveCounts == loaded.reef.waves.map({ $0.events.count }),
                  GeneratedGameIndex.initialCoins == loaded.city.initialCash else {
                throw CatalogError.invalid("El índice generado no coincide con los datos del juego.")
            }
            // XCTest can supply an isolated profile namespace, never a fake game state.
            let fm = FileManager.default
            let root = try fm.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                  appropriateFor: nil, create: true)
            var directory = root.appendingPathComponent("CheeseGuardians", isDirectory: true)
            #if DEBUG
            if let namespace = ProcessInfo.processInfo.environment["CG_TEST_PROFILE"],
               let id = UUID(uuidString: namespace) {
                directory.appendPathComponent("UITest-" + id.uuidString, isDirectory: true)
            }
            #endif
            let persistence = ProfileStore(directory: directory)
            let result = try persistence.load(catalog: loaded) {
                try PlayerProfile(initialCash: GeneratedGameIndex.initialCoins, seed: UInt64.random(in: UInt64.min...UInt64.max))
            }
            catalog = loaded
            profile = result.profile
            store = persistence
            if result.recovered { notice = "Se ha recuperado una copia de tu refugio." }
        } catch {
            problem = error.localizedDescription
        }
    }

    func followSpecies(_ id: Int) {
        change { profile in
            if profile.favoriteSpecies.contains(id) { profile.favoriteSpecies.remove(id) }
            else { profile.favoriteSpecies.insert(id) }
        }
    }
    func followGuardian(_ id: String) {
        change { profile in
            if profile.favoriteGuardians.contains(id) { profile.favoriteGuardians.remove(id) }
            else { profile.favoriteGuardians.insert(id) }
        }
    }
    private func change(_ update: (inout PlayerProfile) -> Void) {
        guard var next = profile, let catalog, let store else { return }
        update(&next)
        do {
            try store.save(next, catalog: catalog)
            profile = next
            notice = nil
        } catch {
            notice = "No se guardó el cambio: \(error.localizedDescription)"
        }
    }
}

struct ContentView: View {
    @StateObject private var model = RefugeModel()
    @State private var section = "home"

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [ink, Color(red: 0.025, green: 0.08, blue: 0.10)],
                               startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
                if let catalog = model.catalog, let profile = model.profile {
                    VStack(spacing: 0) {
                        header(profile)
                        Group {
                            switch section {
                            case "animals": AnimalsPage(catalog: catalog, model: model)
                            case "guardians": GuardiansPage(catalog: catalog, model: model)
                            case "reef": ReefPage(catalog: catalog)
                            default: home(catalog, profile)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        if let notice = model.notice {
                            Text(notice).font(.footnote).foregroundStyle(gold)
                                .padding(8)
                        }
                        navigation
                    }
                    .foregroundStyle(.white)
                } else {
                    ContentUnavailableView("No se pudo abrir el refugio", systemImage: "exclamationmark.triangle",
                                           description: Text(model.problem ?? "No se han cargado los datos."))
                        .foregroundStyle(.white)
                }
            }
            .navigationTitle("")
            #if os(iOS) || os(visionOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
        }
        .preferredColorScheme(.dark)
        .tint(mint)
    }

    private func header(_ profile: PlayerProfile) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: 24, weight: .semibold)).foregroundStyle(gold)
                .accessibilityHidden(true)
            Text("CheeseGuardians").font(.headline.weight(.heavy))
                .accessibilityIdentifier("cg.refuge.title")
                .lineLimit(1).minimumScaleFactor(0.7)
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "circle.hexagongrid.fill").foregroundStyle(gold)
                    .accessibilityHidden(true)
                Text("\(profile.coins.balance)").font(.headline.monospacedDigit())
                    .accessibilityIdentifier("cg.refuge.coins")
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(.white.opacity(0.08), in: Capsule())
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Monedas")
        }
        .padding(.horizontal, 18).padding(.vertical, 15)
    }

    private var navigation: some View {
        HStack(spacing: 2) {
            ForEach(GeneratedGameIndex.tabIDs, id: \.self) { id in
                Button {
                    section = id
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: tabSymbol(id)).font(.system(size: 19, weight: .semibold))
                        Text(tabName(id)).font(.caption.weight(.medium)).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity, minHeight: 55)
                    .foregroundStyle(section == id ? gold : .white.opacity(0.65))
                    .background(section == id ? gold.opacity(0.10) : .clear, in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("cg.tab.\(id)")
                .accessibilityAddTraits(section == id ? .isSelected : [])
            }
        }
        .padding(10)
        .background(.black.opacity(0.22))
    }
    private func tabSymbol(_ id: String) -> String {
        switch id {
        case "animals": return "pawprint.fill"
        case "guardians": return "shield.fill"
        case "reef": return "water.waves"
        default: return "house.fill"
        }
    }
    private func tabName(_ id: String) -> String {
        switch id {
        case "animals": return "Animales"
        case "guardians": return "Guardianes"
        case "reef": return "Arrecife"
        default: return "Refugio"
        }
    }

    private func home(_ catalog: GameCatalog, _ profile: PlayerProfile) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 11) {
                    Image(systemName: "sun.horizon.fill")
                        .font(.system(size: 35, weight: .medium)).foregroundStyle(gold)
                        .accessibilityHidden(true)
                    Text("Tu refugio").font(.system(.largeTitle, design: .rounded).weight(.heavy))
                    Text("Descubre las especies y prepara tu futura patrulla del arrecife.")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.78))
                    HStack {
                        Text("En seguimiento").font(.subheadline)
                        Spacer()
                        Text("\(profile.favoriteSpecies.count + profile.favoriteGuardians.count)")
                            .font(.title2.bold().monospacedDigit()).foregroundStyle(gold)
                            .accessibilityIdentifier("cg.refuge.following")
                    }
                    .padding(.top, 5)
                }
                .padding(22).frame(maxWidth: .infinity, alignment: .leading)
                .background(LinearGradient(colors: [panel, ink], startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: RoundedRectangle(cornerRadius: 25))
                HStack(spacing: 10) {
                    homeTile("Especies", count: catalog.city.animals.count, icon: "pawprint.fill", id: "animals")
                    homeTile("Guardianes", count: catalog.guardians.count, icon: "shield.fill", id: "guardians")
                }
                homeTile("Campaña Reef", count: catalog.reef.waves.count, icon: "water.waves", id: "reef")
                VStack(alignment: .leading, spacing: 8) {
                    Text("Taller de queso").font(.headline)
                    Text("Próxima fase: amasado, incubación y adquisición de ejemplares. Los animales del catálogo todavía no pertenecen a tu colección.")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.7))
                }
                .padding(18).frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 18))
            }
            .padding(18).frame(maxWidth: 850).frame(maxWidth: .infinity)
        }
    }

    private func homeTile(_ label: String, count: Int, icon: String, id: String) -> some View {
        Button {
            section = id
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon).foregroundStyle(mint).font(.title3)
                Text("\(count)").font(.system(.largeTitle, design: .rounded).weight(.heavy))
                    .accessibilityIdentifier("cg.home.count.\(id)")
                HStack {
                    Text(label).font(.subheadline.bold()).lineLimit(1).minimumScaleFactor(0.75)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.caption.bold())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(panel, in: RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("cg.home.open.\(id)")
    }
}

private struct AnimalsPage: View {
    let catalog: GameCatalog
    @ObservedObject var model: RefugeModel
    @State private var query = ""
    @State private var tier = 0
    @State private var following = false
    private var filtered: [AnimalSpecies] {
        let byID = Dictionary(uniqueKeysWithValues: catalog.city.animals.map { ($0.id, $0) })
        let ids = tier == 0 ? GeneratedGameIndex.speciesIDs : GeneratedGameIndex.speciesIDsByTier[tier - 1]
        return ids.compactMap { byID[$0] }.filter {
            (query.isEmpty || $0.nameES.localizedStandardContains(query)) &&
            (!following || model.profile?.favoriteSpecies.contains($0.id) == true)
        }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            pageTitle("Atlas de animales", subtitle: "\(filtered.count) especies")
            TextField("Buscar una especie", text: $query)
                .textFieldStyle(.roundedBorder)
                .accessibilityIdentifier("cg.animals.search")
            HStack {
                Picker("Rareza", selection: $tier) {
                    Text("Todas").tag(0)
                    ForEach(1...6, id: \.self) { Text(catalog.city.rarities[$0 - 1].name).tag($0) }
                }
                .accessibilityIdentifier("cg.animals.rarity")
                Spacer()
                Toggle("Seguidos", isOn: $following).toggleStyle(.switch)
                    .accessibilityIdentifier("cg.animals.followingFilter")
            }
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(filtered) { animal in
                        NavigationLink {
                            AnimalDetail(animal: animal, rarity: catalog.city.rarities[animal.tier - 1], model: model)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(animal.nameES).font(.headline)
                                    Text(animal.habitat + " · " + catalog.city.rarities[animal.tier - 1].name)
                                        .font(.caption).foregroundStyle(.white.opacity(0.65))
                                }
                                Spacer()
                                if model.profile?.favoriteSpecies.contains(animal.id) == true {
                                    Image(systemName: "star.fill").foregroundStyle(gold)
                                }
                                Image(systemName: "chevron.right").font(.caption)
                            }
                            .padding(15).background(panel, in: RoundedRectangle(cornerRadius: 15))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("cg.animal.\(animal.id)")
                    }
                }
            }
        }.padding(.horizontal, 18).padding(.bottom, 8)
    }
}
private struct AnimalDetail: View {
    let animal: AnimalSpecies
    let rarity: Rarity
    @ObservedObject var model: RefugeModel
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                pageTitle(animal.nameES, subtitle: animal.habitat)
                statRow("Rareza", rarity.name)
                statRow("Familia", animal.family)
                statRow("Rango", "\(animal.rank)")
                statRow("Ingreso de referencia", animal.income.formatted())
                statRow("Ritual", animal.ritual)
                Button {
                    model.followSpecies(animal.id)
                } label: {
                    Label(model.profile?.favoriteSpecies.contains(animal.id) == true ? "Quitar seguimiento" : "Seguir especie",
                          systemImage: model.profile?.favoriteSpecies.contains(animal.id) == true ? "star.fill" : "star")
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(.borderedProminent).tint(gold).foregroundStyle(ink)
                .accessibilityIdentifier("cg.animal.follow")
                Text("Entrada del atlas. Aún no es un ejemplar de tu colección.").font(.footnote).foregroundStyle(.secondary)
            }.padding(24)
        }
        .navigationTitle("Especie")
        #if os(iOS) || os(visionOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}
private struct GuardiansPage: View {
    let catalog: GameCatalog
    @ObservedObject var model: RefugeModel
    @State private var query = ""
    @State private var onlySea = false
    var body: some View {
        let rows = GeneratedGameIndex.guardianIDs.compactMap { catalog.arena.items[$0] }
            .filter { (query.isEmpty || $0.es.localizedStandardContains(query)) && (!onlySea || $0.family == "sea") }
        VStack(alignment: .leading, spacing: 12) {
            pageTitle("Guardianes", subtitle: "\(rows.count) fichas tácticas")
            TextField("Buscar guardián", text: $query).textFieldStyle(.roundedBorder)
                .accessibilityIdentifier("cg.guardians.search")
            Toggle("Solo guardianes marinos", isOn: $onlySea)
            ScrollView {
                LazyVStack(spacing: 9) {
                    ForEach(rows) { item in
                        NavigationLink {
                            GuardianDetail(item: item, model: model)
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: item.family == "sea" ? "water.waves" : "shield.fill")
                                    .foregroundStyle(mint).font(.title2)
                                    .frame(width: 42, height: 42)
                                    .background(.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 10))
                                    .accessibilityHidden(true)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.es).font(.headline)
                                    Text("\(item.cost) perlas · \(item.forms?.count ?? 0) formas")
                                        .font(.caption).foregroundStyle(.white.opacity(0.7))
                                }
                                Spacer()
                                if model.profile?.favoriteGuardians.contains(item.id) == true {
                                    Image(systemName: "star.fill").foregroundStyle(gold)
                                }
                                Image(systemName: "chevron.right").font(.caption)
                            }
                            .padding(14).background(panel, in: RoundedRectangle(cornerRadius: 15))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("cg.guardian.\(item.id)")
                    }
                }
            }
        }.padding(.horizontal, 18).padding(.bottom, 8)
    }
}
private struct GuardianDetail: View {
    let item: ArenaItem
    @ObservedObject var model: RefugeModel
    @State private var formID = "I"
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 17) {
                pageTitle(item.es, subtitle: item.en)
                Text(item.effectES).font(.body)
                Picker("Forma", selection: $formID) {
                    ForEach(["I","II","A","B"], id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("cg.guardian.form")
                if let form = item.forms?[formID] {
                    statRow("Daño", form.D.formatted())
                    statRow("Alcance", form.R.formatted())
                    statRow("Intervalo", form.T.formatted() + " s")
                    statRow("Coste", "\(form.cost) perlas")
                }
                statRow("Mejoras de catálogo", "\(GeneratedGameIndex.upgradeCountsByItem[item.id] ?? 0)")
                Button {
                    model.followGuardian(item.id)
                } label: {
                    Label(model.profile?.favoriteGuardians.contains(item.id) == true ? "Quitar seguimiento" : "Seguir guardián",
                          systemImage: "star")
                        .frame(maxWidth: .infinity, minHeight: 48)
                }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(ink)
                    .accessibilityIdentifier("cg.guardian.follow")
                Text("Ficha táctica. El modelo 3D y el comportamiento en combate se verificarán antes de ser habilitados.")
                    .font(.footnote).foregroundStyle(.secondary)
            }.padding(24)
        }
        .navigationTitle("Guardián")
        #if os(iOS) || os(visionOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}
private struct ReefPage: View {
    let catalog: GameCatalog
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                pageTitle("Refugio de coral", subtitle: "\(GeneratedGameIndex.waveCounts.count) oleadas · \(GeneratedGameIndex.waveCounts.reduce(0,+)) enemigos")
                ReefMap(reef: catalog.reef)
                    .frame(height: 190)
                    .accessibilityLabel("Plan de las dos rutas del arrecife, doce posiciones de defensa y nido.")
                Text("Plan de campaña").font(.headline)
                ForEach(catalog.reef.waves) { wave in
                    HStack {
                        Text("\(wave.n)").font(.title3.bold().monospacedDigit()).foregroundStyle(gold)
                            .frame(width: 35)
                        VStack(alignment: .leading) {
                            Text(wave.es).font(.headline)
                            Text(wave.focusES).font(.caption).foregroundStyle(.white.opacity(0.6))
                        }
                        Spacer()
                        Text("\(GeneratedGameIndex.waveCounts[wave.n - 1])").font(.title3.bold().monospacedDigit())
                    }
                    .padding(13).background(panel, in: RoundedRectangle(cornerRadius: 13))
                    .accessibilityIdentifier("cg.reef.wave.\(wave.n)")
                }
                Text("La campaña se muestra desde los datos originales. El combate será habilitado tras implementar y validar sus reglas.")
                    .font(.footnote).foregroundStyle(.secondary)
            }.padding(18).frame(maxWidth: 850).frame(maxWidth: .infinity)
        }
    }
}
private struct ReefMap: View {
    let reef: ReefCatalog
    var body: some View {
        Canvas { context, size in
            let inset: CGFloat = 24
            func point(_ xy: [Double]) -> CGPoint {
                CGPoint(x: inset + CGFloat((xy[0] + 105) / 210) * (size.width - 2*inset),
                        y: inset + CGFloat((xy[1] + 60) / 120) * (size.height - 2*inset))
            }
            for key in ["A","B"] {
                guard let route = reef.paths[key], let start = route.first else { continue }
                var path = Path()
                path.move(to: point(start))
                for xy in route.dropFirst() { path.addLine(to: point(xy)) }
                context.stroke(path, with: .color(mint.opacity(0.20)), style: StrokeStyle(lineWidth: 16, lineCap: .round, lineJoin: .round))
                context.stroke(path, with: .color(mint), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [4,5]))
            }
            for xy in reef.classicAnchors.values where xy.count == 2 {
                let p = point(xy)
                let rect = CGRect(x:p.x-5,y:p.y-5,width:10,height:10)
                context.fill(Path(ellipseIn: rect), with: .color(gold))
            }
            if reef.nest.count == 2 {
                let p = point(reef.nest)
                context.fill(Path(ellipseIn: CGRect(x:p.x-12,y:p.y-12,width:24,height:24)), with: .color(.white))
                context.fill(Path(ellipseIn: CGRect(x:p.x-7,y:p.y-7,width:14,height:14)), with: .color(gold))
            }
        }
        .background(LinearGradient(colors: [panel, ink], startPoint: .top, endPoint: .bottom),
                    in: RoundedRectangle(cornerRadius: 20))
    }
}
private func pageTitle(_ title: String, subtitle: String) -> some View {
    VStack(alignment: .leading, spacing: 4) {
        Text(title).font(.system(.largeTitle, design: .rounded).weight(.heavy))
        Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
    }.frame(maxWidth: .infinity, alignment: .leading)
}
private func statRow(_ label: String, _ value: String) -> some View {
    HStack {
        Text(label).foregroundStyle(.secondary)
        Spacer()
        Text(value).fontWeight(.semibold).multilineTextAlignment(.trailing)
    }.padding(12)
        .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 10))
}
