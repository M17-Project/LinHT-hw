# Changelog

All notable hardware changes to LinHT are documented in this file. The project
uses board revisions instead of semantic versioning.

## [Rev D] - 2026-12-01

Tagged `revD`; board date 2026-12-01. Ordered for production on 2026-12-11,
not tested yet.

### Changed

- C67 in the PA output network changed from 3 pF to 4.7 pF
  (GJM1555C1H4R7BB01D) to move the match towards the 70 cm band.
- Ground islands under the charger switch nodes to reduce the charger noise.
- Exposed gold-plated ground strip on the chassis side along the top and side
  edges and under the SMA flange, with stitching vias, for more contact to the
  chassis.
- USB-C connector shield connected to ground (its pads had no net).
- UPDI test points labelled GND, 3V3, TXD and RXD on the silkscreen.
- D6 not populated.
- Q2 and Q6 (PA enable) changed from BSS138 to DMG2302UK-7 (VGS(th) 1.0 V
  maximum), because the gates are driven from 1.8 V.
- Y1 uses a symbol of the ECS-TXO-20CSMV4 TCXO with pins 1 and 2 as GND
  (#70). The connections are unchanged.
- Thermal relief with 0.2 mm spokes on the GND pads of small passives
  (custom DRC rule `linht-hw.kicad_dru`) against tombstoning in reflow.
  On the RF sheet only for the SX1255 decoupling capacitors C1, C5, C7, C9
  and C10.
- PCB stack-up in KiCad set to the JLCPCB stack-up JLC061011-2116 (as
  ordered for Rev C): 1 oz copper on all layers (outer 0.035 mm, inner
  0.03 mm), 2116 prepreg 0.109 mm (εr 4.16) on the outer layers, 0.1 mm
  cores, 2 × 7628 prepreg 0.406 mm in the middle, 1.0 mm board, ENIG.
  The old stack-up had 0.5 oz outer copper and other dielectric
  thicknesses. The order README of kicad-fab names this stack-up.
- Fabrication files made by kicad-fab (kicad-builder 10.0.8-1.0.6, pinned in
  CI) instead of `kikit fab`. The V-cuts of the JLCPCB panel are now in the
  outline Gerber: JLCPCB reads V-cuts only from the outline, and the Rev C
  panel (V-cuts in a separate CmtUser Gerber) came without V-cuts. The build
  checks ERC, DRC, the BOM fields and the JLCPCB panel rules. New: a README
  with the order form values, Mouser order, panel BOM and positions. The
  PCBWay Gerbers are not made any more.
- Panel to the JLCPCB rules: 3 tooling holes of 1.152 mm and 3 fiducials
  (1 mm copper, 2 mm mask opening) in the top and bottom rails, 5.5 mm from
  the panel edge.
- Copper zones 0.4 mm from the board edge (custom DRC rule): JLCPCB needs
  copper >= 0.4 mm from a V-cut. The pad of H7 is 3.1 mm instead of 3.8 mm
  (0.075 mm from the right V-cut before). The via and track of D9 at J11
  moved away from the bottom edge.
- 3D models for the SMA connector and the volume/ON-OFF potentiometer, and
  realistic colours of the SoM, battery connector, 2.5 mm jack and GNSS models.

## [Rev C] - 2026-07-14

Tagged `revC`; board date 2026-07-14. Works and can be manufactured. Known
limitations: noise from the battery charger, and the PA output match loses some
power at the low end of the 70 cm band.

### Changed

- Isolated the side button voltage domains: the ATtiny826 reads the physical
  button and drives the 1.8 V SoM input as open-drain.
- Connected the TLV320AIC3100 reset input to SoM GPIO pin 110.
- Replaced the 12.288 MHz audio oscillator with a 12 MHz ECS-2520MV oscillator
  and removed the codec MCLK connection to the SoM.
- Replaced obsolete inductors with `SRN6028C-4R7M` and `0402HP-20NXGRW`.
- Replaced the on-board GNSS chip antenna with a TE `1909763-1` U.FL-class
  connector for an external antenna.
- Added thermal relief to small ground-connected footprints and resolved PCB
  DRC errors and warnings.

## [Rev B] - 2026-02-16

### Added

- Added a `GRF5604` RF power amplifier and `SKY13330-397LF` RF switch.
- Added two `PE4312C-Z` digital step attenuators to the RF input path.
- Added the Quectel `LG77LICMD` GNSS receiver with an
  `ANT8010LL05R1516A` chip antenna.
- Added USB-C battery charging based on `BQ25792RQMR`, including a battery
  PPTC fuse and thermistor interface.
- Added an `ATtiny826` power-management controller and changed the 5 V
  converter to `TPS565242DRLR`.

### Changed

- Replaced the WM8960 audio codec with `TLV320AIC3100IRHBR` and added a
  dedicated 1.8 V I/O supply.
- Updated the PCB layout, grounding, component metadata, fabrication outputs,
  and panelization for prototype manufacturing.

## [Rev A] - 2025-09-14

- Built four proof-of-concept prototypes around the MCM-iMX93 SoM and SX1255
  direct-IQ RF front-end.
- Validated Linux boot, USB development access, display integration, and the
  initial SDR and DSP architecture.

[Rev D]: https://github.com/M17-Project/LinHT-hw/releases/tag/revD
[Rev C]: https://github.com/M17-Project/LinHT-hw/releases/tag/revC
[Rev B]: https://github.com/M17-Project/LinHT-hw/releases/tag/revB
[Rev A]: https://github.com/M17-Project/LinHT-hw/releases/tag/revA
