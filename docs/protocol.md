# RS-485 protocol (generation 3 head)

The PC (LabVIEW, `SensorCommunicator.vi` / `SendLoop.vi` / `Parse.vi` / `Checksum.vi`) talks to the head's controller board over RS-485. Every frame is 8 bytes:

`ADDR CMD DATA1 DATA2 DATA3 DATA4 DATA5 CHECKSUM`

The device address is 1. Command codes below 100 go from the PC to the head, and codes above 100 go from the head to the PC.

## PC → head

| Command | CMD | DATA1 | DATA2 | DATA3 | DATA4 | DATA5 |
|---|---|---|---|---|---|---|
| Start (motors on) | 1 | 0 | 0 | 0 | 0 | 0 |
| Calibrate (find zero) | 2 | 0 | 0 | 0 | 0 | 0 |
| Measure | 3 | 0 | 0 | 0 | 0 | 0 |
| Move to angle and measure | 4 | pan angle MSB | pan angle LSB | tilt angle MSB | tilt angle LSB | speed |
| Status request | 5 | 0 | 0 | 0 | 0 | 0 |
| Stop (motors off) | 6 | 0 | 0 | 0 | 0 | 0 |
| Request measured data | 7 | 0 | 0 | 0 | 0 | 0 |
| Close (park, close lid) | 8 | 0 | 0 | 0 | 0 | 0 |

## Head → PC

| Response | CMD | DATA1 | DATA2 | DATA3 |
|---|---|---|---|---|
| OK | 101 | 0 | 0 | 0 |
| Error | 102 | error code | extra MSB | extra LSB |
| Status | 103 | status code | extra MSB | extra LSB |
| Measured data | 104 | distance mm MSB | distance mm LSB | 0 |

## Codes

| Error code | Meaning | | Status code | Meaning |
|---|---|---|---|---|
| 20 | moving | | 0 | ready |
| 21 | out of range | | 21 | calibrating |
| 22 | not calibrated | | 41 | moving |
| 23 | cannot move | | 81 | closing lid |
| 24 | lid closed | | | |

Speed byte: 2 = fastest, 255 = slowest, 5 = recommended.

The checksum rule is implemented in `Checksum.vi`.

The source spreadsheet is `RS485 Functions V2.0.xlsx`; this page is a transcription.
