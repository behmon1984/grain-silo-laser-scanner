# Hardware (generation 4)

Altium Designer 13 projects for the speed-dome based head driven by a BeagleBone Black.

- `Hat/`, `Hat.PrjPCB`, `Hat_Isolator.SchDoc`: BeagleBone Black hat with stepper-driver interface and opto-isolation
  (`BidirectionalOptocoupler.SchDoc`, `UnidirectionalOptocoupler.SchDoc`).
- `PowerSupply.*`: power supply board.
- `Top.*`, `Bottom.*`, `PTZ.DsnWrk`, `PTZlib.*`: boards for the pan-tilt (PTZ) head.
- `Output/`: Gerber files and design-rule-check reports.
- `*.cdr`: CorelDRAW print/layout artwork.

The BeagleBone Black footprint and schematic library (`BeagleBone_Black_RevB4.*`, `BEAGLEBONEBLACK_REV A5B.SCHLIB`)
come from the BeagleBoard.org reference design, licensed CC BY-SA 3.0. This folder is therefore
shared under CC BY-SA 3.0 as well.

The software that ran on the BeagleBone is not part of this archive.
