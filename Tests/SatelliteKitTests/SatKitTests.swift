/*╔══════════════════════════════════════════════════════════════════════════════════════════════════╗
  ║ SatKitTests.swift                                                                                ║
  ║                                                                                                  ║
  ║ Created by Gavin Eadie on Jan07/17 ... Copyright 2017-25 Ramsay Consulting. All rights reserved. ║
  ╚══════════════════════════════════════════════════════════════════════════════════════════════════╝*/

// swiftlint statement_position

import Testing
import Foundation
@testable import SatelliteKit

struct SwiftTests {

    @Test func version() {
        print(SatelliteKit.version)
    }

    @Test func prop1() {

        do {
            let elements = try Elements("ISS (ZARYA)",
                                        "1 25544U 98067A   18039.95265046  .00001678  00000-0  32659-4 0  9999",
                                        "2 25544  51.6426 297.9871 0003401  86.7895 100.1959 15.54072469 98577")

            print(elements.debugDescription())

            print("mean altitude    (Kms): \((elements.a₀ - 1.0) * EarthConstants.Rₑ)")

            let propagator = selectPropagator(tle: elements)

            let pv1 = try propagator.getPVCoordinates(minsAfterEpoch: 10.0)
            print(pv1.debugDescription())
            print(String(format: "radius1 %10.1f", pv1.position.magnitude()))

            let pv2 = try propagator.getPVCoordinates(minsAfterEpoch: 10.0 + 1.0/60.0)
            print(pv2.debugDescription())
            print(String(format: "radius2 %10.1f", pv2.position.magnitude()))
            print(String(format: "r2 - r1 %10.1f", (pv2.position - pv1.position).magnitude()))

            let pv3 = try propagator.getPVCoordinates(minsAfterEpoch: 10.0 + 2.0/60.0)
            print(pv3.debugDescription())
            print(String(format: "radius3 %10.1f", pv3.position.magnitude()))
            print(String(format: "r3 - r2 %10.1f", (pv3.position - pv2.position).magnitude()))

        } catch {

            print(error)

        }

    }

    @Test func prop2() {

        do {
            let tle = try Elements("INTELSAT 39 (IS-39)",
                                   "1 44476U 19049B   19348.07175972  .00000049  00000-0  00000+0 0  9993",
                                   "2 44476   0.0178 355.6330 0000615 323.6584 210.9460  1.00270455  1345")

            print(tle.debugDescription())

            print("mean altitude    (Kms): \((tle.a₀ - 1.0) * EarthConstants.Rₑ)")

            let propagator = selectPropagator(tle: tle)

            let pv1 = try propagator.getPVCoordinates(minsAfterEpoch: 10.0)
            print(pv1.debugDescription())
            print(String(format: "radius1 %10.1f", pv1.position.magnitude()))

            let pv2 = try propagator.getPVCoordinates(minsAfterEpoch: 10.0 + 1.0/60.0)
            print(pv2.debugDescription())
            print(String(format: "radius2 %10.1f", pv2.position.magnitude()))
            print(String(format: "r2 - r1 %10.1f", (pv2.position - pv1.position).magnitude()))

            let pv3 = try propagator.getPVCoordinates(minsAfterEpoch: 10.0 + 2.0/60.0)
            print(pv3.debugDescription())
            print(String(format: "radius3 %10.1f", pv3.position.magnitude()))
            print(String(format: "r3 - r2 %10.1f", (pv3.position - pv2.position).magnitude()))

        } catch {

            print(error)

        }

    }

    // 12-hour orbits with e₀ > 0.65, two days after epoch. The elements and the expected positions (km) are
    // satellites 08195, 09880, 21897 and 22674 of the SGP4 verification set that comes with Vallado's code.
    @Test(arguments: [
        (day: 176.33215444, i₀: 64.1586, Ω₀: 279.0717, e₀: 0.6877146, ω₀: 264.7651, M₀: 20.2257, n₀: 2.00491383,
         drag: 0.11873e-3, x: 3417.20931586, y: -16038.79510665, z: 1894.74934058),
        (day: 176.56157475, i₀: 64.5968, Ω₀: 349.3786, e₀: 0.7069051, ω₀: 270.0229, M₀: 16.3320, n₀: 2.00813614,
         drag: 0.10000e-3, x: 15500.53445068, y: -1332.90981042, z: 3419.72315308),
        (day: 176.02341244, i₀: 62.1749, Ω₀: 198.0096, e₀: 0.7421690, ω₀: 253.0462, M₀: 20.1561, n₀: 2.01269994,
         drag: -0.13525e-3, x: -17246.31075678, y: -7890.72601508, z: 4315.39410307),
        (day: 176.55909107, i₀: 63.5035, Ω₀: 354.4452, e₀: 0.7541712, ω₀: 253.3264, M₀: 18.7754, n₀: 1.96679808,
         drag: 0.29868e-3, x: -7331.65006707, y: -604.17323419, z: -2723.51014575)
    ])
    func halfDayOrbits(_ sat: (day: Double, i₀: Double, Ω₀: Double, e₀: Double, ω₀: Double, M₀: Double, n₀: Double,
                               drag: Double, x: Double, y: Double, z: Double)) throws {
        let jan0 = 20454.0                                          // days from 1950 to day 0 of 2006
        let elements = Elements(commonName: "", noradIndex: 0, launchName: "", t₀: Date(ds1950: jan0 + sat.day),
                                e₀: sat.e₀, i₀: sat.i₀, ω₀: sat.ω₀, Ω₀: sat.Ω₀, M₀: sat.M₀, n₀: sat.n₀,
                                ephemType: 0, tleClass: "U", tleNumber: 0, revNumber: 0, dragCoeff: sat.drag)

        let pv = try selectPropagator(tle: elements).getPVCoordinates(minsAfterEpoch: 2880.0)
        let miss = pv.position - Vector(sat.x * 1000.0, sat.y * 1000.0, sat.z * 1000.0)
        #expect(miss.magnitude() < 0.01)                            // meters
    }

    @Test func azEl() {

        let jdate = Date().julianDate
        print("  Julian Ddate: \(jdate)")

        let moonCele = lunarGeo(julianDays: jdate)
        print(" Moon (Dec/RA): \(moonCele)°")

        let azelx = azel(time: Date(), site: (+42.0, -84.0), cele: (moonCele.1, moonCele.0))
        print("       (Az/El): \(azelx)°")

    }

    @Test func conversion() {
        let sat = Satellite(
            "ISS (ZARYA)",
            "1 25544U 98067A   18039.95265046  .00001678  00000-0  32659-4 0  9999",
            "2 25544  51.6426 297.9871 0003401  86.7895 100.1959 15.54072469 98577")

        #expect(abs(JD.epoch2000 - sat.minsAfterEpoch(sat.julianDay(JD.epoch2000))) < 1e-7)
        #expect(abs(999.9 - sat.julianDay(sat.minsAfterEpoch(999.9))) < 1e-10)
    }

}
