import SwiftUI
import Charts

/// Il diario del 2020, in sola lettura.
///
/// Non entra nel database dell'app, non si somma ai dati nuovi e non viene
/// convertito. La sua scala della consistenza va da 0 a 5 e cresce in modo
/// monotono, con lo 0 come valore peggiore; quella di oggi ha sette livelli e
/// l'ottimo al centro. Non esiste una conversione fra le due, e inventarne una
/// produrrebbe una serie storica che sembra continua senza esserlo.
struct ArchivioView: View {
    private let archivio = Archivio2020.daBundle()

    var body: some View {
        ScrollView {
            if let a = archivio {
                VStack(alignment: .leading, spacing: 20) {
                    intestazione(a)
                    Nota(colore: .orange, testo: Text("Made-up data: nobody lived these days. They show what a diary looks like, and they enter no calculation."))
                    numeri(a)
                    consistenza(a)
                    fastidio(a)
                    fasce(a)
                }
                .padding()
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            } else {
                Text("Archive not available.").foregroundStyle(.secondary).padding()
            }
        }
        .navigationTitle("Example diary")
    }

    private func intestazione(_ a: Archivio2020) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("A diary invented as an example").font(.headline)
            if let periodo = periodoLeggibile(a) {
                Text(periodo).font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Le date arrivano dal file in forma ISO: qui vanno lette da una persona.
    private func periodoLeggibile(_ a: Archivio2020) -> String? {
        let iso = DateFormatter()
        iso.dateFormat = "yyyy-MM-dd"
        iso.locale = Locale(identifier: "en_US_POSIX")
        guard let da = a.periodo.from.flatMap(iso.date(from:)),
              let al = a.periodo.to.flatMap(iso.date(from:)) else { return nil }
        return String(localized: "from \(da.formatted(date: .long, time: .omitted)) to \(al.formatted(date: .long, time: .omitted))")
    }

    private func numeri(_ a: Archivio2020) -> some View {
        Sezione("In numbers") {
            let c = a.conteggi
            HStack(spacing: 10) {
                Pillola(valore: "\(c.giorniCoperti)", etichetta: "days of \(c.giorniDiCalendario)")
                Pillola(valore: "\(c.eventi)", etichetta: "events")
                Pillola(valore: "\(c.pasti)", etichetta: "meals")
            }
        }
    }

    private func consistenza(_ a: Archivio2020) -> some View {
        Sezione("Consistency, from 0 to 5") {
            let d = a.distribuzioneConsistenza
            Chart(0...5, id: \.self) { livello in
                BarMark(x: .value("Level", "\(livello)"),
                        y: .value("Times", d[livello] ?? 0))
                .foregroundStyle(Color.brown.opacity(0.8))
                .cornerRadius(3)
            }
            .frame(height: 130)
        }
    }

    private func fastidio(_ a: Archivio2020) -> some View {
        Sezione("Discomfort, from 0 to 5") {
            let d = a.distribuzioneFastidio
            Chart(0...5, id: \.self) { livello in
                BarMark(x: .value("Level", "\(livello)"),
                        y: .value("Times", d[livello] ?? 0))
                .foregroundStyle(Color.orange.opacity(0.75))
                .cornerRadius(3)
            }
            .frame(height: 130)
        }
    }

    private func fasce(_ a: Archivio2020) -> some View {
        Sezione("Which meals got recorded") {
            Chart(a.pastiPerFascia, id: \.chiave) { voce in
                BarMark(x: .value("Times", voce.conteggio),
                        y: .value("Slot", voce.etichetta))
                    .foregroundStyle(Color.accentColor.opacity(0.8))
                    .cornerRadius(3)
            }
            .frame(height: 170)
        }
    }
}
