diff --git a/MANUAL.md b/MANUAL.md
index 472876f..f5fba74 100644
--- a/MANUAL.md
+++ b/MANUAL.md
@@ -1,13 +1,18 @@
-# WINUSB 1.2 — USB, Thunderbolt and touchpad driver for DOS, Windows 1.x / 2.x / 3.x / 95 / 98 / ME
+# WINUSB 1.2 — USB 1.1 (UHCI/OHCI) and touchpad driver for DOS, Windows 1.x / 2.x / 3.x / 95 / 98 / ME
 
 The complete manual. **README.md** has the short overview and the installation.
 
 WINUSB is a USB stack written from scratch for MS-DOS 5 / 6, Windows 1.0x, 2.x, 3.0, 3.1 /
 Windows for Workgroups 3.11 and Windows 95 / 98 / ME:
 
-* **Host controllers:** UHCI, OHCI, EHCI (USB 2.0), xHCI (USB 3.x)
-* **Mass storage:** Bulk-Only (BOT) and **UAS** (USB Attached SCSI; with streams on USB 3,
-  without on USB 2), 4K-sector devices, write protection, media change
+* **This build is for a 486 and USB 1.1 only.** The time stamp counter path has been
+  removed (the 8254 system timer is always the time base), and the EHCI (USB 2.0), xHCI
+  (USB 3.x), USB4 / Thunderbolt and NVMe host support is not compiled in. It still runs on a
+  later CPU, but without the TSC and without USB 2.0 / 3.x: a USB 2.0 card is driven through
+  its UHCI companion at full / low speed (12 Mbit/s at most).
+* **Host controllers:** UHCI and OHCI (USB 1.1)
+* **Mass storage:** Bulk-Only (BOT) and **UAS** (USB Attached SCSI), 4K-sector devices,
+  write protection, media change
 * **HID:** keyboard (LEDs, typematic, Pause / PrintScreen), mouse (5 buttons, **wheel**,
   horizontal wheel) and **absolute pointers** (USB tablets, touch screens, graphics
   tablets, the "usb-tablet" of virtual machines)
@@ -30,11 +35,6 @@ Windows for Workgroups 3.11 and Windows 95 / 98 / ME:
   **WINCAM.EXE**: live picture, photos (BMP), video (AVI) (§5a)
 * **USB Audio 1.0 / 2.0** sound cards, headsets, DACs and **USB MIDI** output (through
   **WINSOUND.DRV** on Windows 3.0 MME / 3.1; §5)
-* **USB4 / Thunderbolt** host support (§4b): host router / NHI driver, software connection
-  manager for USB4 and Thunderbolt 1–3 devices, Intel firmware connection manager (ICM);
-  **NVMe** disks behind **PCIe tunnels** (read / write, hot plug, drive letters) and the xHCI
-  controllers of docks, **USB3 tunnels** (hubs and devices on USB4 links); PCIe hot plug
-  under DOS (bus and BAR assignment)
 * **USB CD/DVD drives** in DOS through MSCDEX (`WINUCD.SYS`) and on Windows 95/98/ME
 * **Dynamic drive letters**, hot plug and **safe removal**
 * **USBTREE.EXE** (Windows) and **WININFO.EXE** (DOS): detailed USB tree and descriptors
@@ -102,11 +102,11 @@ Files used by several systems are in each of their folders. The installer is run
 
 ## 1. Requirements
 
-* Pentium or later processor with a time stamp counter (also SoCs that have one but do not
-  report it through CPUID, such as the Vortex86 DX / SX / EX), MS-DOS 5.0 / 6.x / 7.x / 8.0
-  or FreeDOS, **HIMEM.SYS** (or another XMS driver: JEMMEX, HIMEMX; with or without
-  EMM386 / JEMM386), PCI bus. The DOS driver can be loaded high (`DEVICEHIGH`) or with a
-  device loader such as DEVLOAD.
+* 486 processor, MS-DOS 5.0 / 6.x / 7.x / 8.0 or FreeDOS, **HIMEM.SYS** (or another XMS
+  driver: JEMMEX, HIMEMX; with or without EMM386 / JEMM386), PCI bus. This build has no
+  Pentium / TSC path: the time base is always the 8254 channel 0 (1.193182 MHz), it executes
+  no RDTSC and needs no CPUID. It still runs on a later CPU, but without the TSC. The DOS
+  driver can be loaded high (`DEVICEHIGH`) or with a device loader such as DEVLOAD.
 * Windows (optional):
   * **3.0, 3.1, WfW 3.11:** everything (sound on Windows 3.0 needs the Multimedia
     Extensions)
@@ -333,7 +333,7 @@ How it works:
   `CM_Register_Device_Driver`, takes the resources at `CONFIG_START`, starts the controller,
   and lets go of it at `CONFIG_STOP / REMOVE` (Disable / Remove in Device Manager work;
   after suspend it is started again at `CONFIG_APM`). Several controllers run in one core
-  and are started together (UHCI / OHCI next to EHCI, xHCI port routing).
+  and are started together (UHCI and OHCI; this build does not start EHCI or xHCI).
 * The VxD is the **enumerator** of the controller devnode (`CM_Register_Enumerator`): USB
   devices become child devnodes with the id `WINUSB\VID_xxxx&PID_yyyy\<controller><port
   path>` (hardware / compatible ids `WINUSB\HID`, `WINUSB\HUB`, `WINUSB\STORAGE`,
@@ -474,16 +474,16 @@ listing the drive).
 | `/NORELOC` | do not move PCI resources from above 4 GB at boot |
 | `/ALL4G` | move every device below 4 GB at boot, not only the WINDRV devices |
 | `/NOPS2` | leave the PS/2 mouse to DOS / the BIOS and Windows' own driver |
-| `/NOXHCI`, `/NOEHCI`, `/NOOHCI`, `/NOUHCI` | leave controllers of that kind to the BIOS |
-| `/NOROUTE` | do not route the EHCI ports to xHCI on Intel 7 / 8 / 9 series |
+| `/NOXHCI`, `/NOEHCI`, `/NOOHCI`, `/NOUHCI` | leave controllers of that kind to the BIOS (EHCI / xHCI are not driven here anyway) |
+| `/NOROUTE` | accepted, no effect (no EHCI / xHCI port routing in this build) |
 | `/NOI2C` | no I2C touchpads / touch screens (§4a) |
 | `/NOTP`  | PS/2 touchpads stay in their mouse mode, no SMBus (§4a) |
 | `/NOSMB` | touchpads on PS/2 only, not on SMBus (§4a) |
-| `/NOTB`  | no USB4 / Thunderbolt host support (§4b) |
-| `/NOTBPCIE` | no PCIe tunnels (no NVMe and dock xHCI, USB3 only) |
-| `/NOTBUSB` | no USB3 tunnels on USB4 links |
-| `/PCIHP` | watch every hot-plug capable PCIe port, Thunderbolt or not (ExpressCard, PCIe slots) |
-| `/NVME`, `/NONVME` | NVMe controllers behind tunnels: also take over the one the BIOS started / never use them |
+| `/NOTB`  | accepted, no effect (no USB4 / Thunderbolt in this build) |
+| `/NOTBPCIE` | accepted, no effect |
+| `/NOTBUSB` | accepted, no effect |
+| `/PCIHP` | accepted, no effect (no PCIe hot plug in this build) |
+| `/NVME`, `/NONVME` | accepted, no effect (NVMe is not part of this build) |
 | `/DOSDISK` | accepted for compatibility, no effect: the DOS driver gives drive letters with Windows 95/98/ME installed too |
 | `/SPEED:n` | pointer speed of USB mice, touchpads and (Windows) PS/2 mice, 25 to 400 percent (default 100) |
 | `/Q`     | quiet: only error messages on the screen at boot |
@@ -540,8 +540,10 @@ listing the drive).
   IntelliMouse Explorer mode (4-byte packets, wheel, buttons 4 and 5). On Windows 9x the VxD
   answers the INT 15h C2h calls so that Windows' mouse drivers do not program the mouse again
   through the BIOS.
-* **xHCI:** on Intel 7 / 8 series the EHCI ports are routed to xHCI; burst / streams at USB 3
-  speed. **EHCI:** low / full-speed devices go to the companion UHCI / OHCI or to the hub's TT.
+* **UHCI / OHCI:** low and full speed (1.5 / 12 Mbit/s). This build has no EHCI / xHCI, so
+  high-speed (480 Mbit/s) and SuperSpeed devices fall back to full speed or are not used;
+  low / full-speed devices use the companion controller directly (a USB 2.0 hub's TT is not
+  needed).
 * **Several keyboards:** NumLock / CapsLock / ScrollLock LEDs are kept the same on all USB
   keyboards and the PS/2 keyboard; modifier keys (Shift, Ctrl, Alt) are shared (Shift held
   on one keyboard is not released by a Shift released on another).
@@ -625,6 +627,11 @@ of Windows 1.0x–3.11 and Windows 95/98/ME.
 
 ## 4b. USB4 / Thunderbolt
 
+**Not part of this build.** The 486 / USB 1.1 driver has no NHI, ICM, tunnel or PCIe hot
+plug code: the binaries `WINUSB.SYS` / `WINUCORE.BIN` / `WINUSB.VXD` / `WINUSB.386` only
+contain the UHCI and OHCI host controllers. The text below describes the full WINDRV WINUSB
+only, and `WININFO /B` reports "no Thunderbolt / USB4 host interface" here.
+
 WINUSB finds the **NHI** (Native Host Interface) of a Thunderbolt / USB4 host controller
 (PCI class 08/80 and the known device ids on Intel; class 0C/03/40 on USB4, AMD and ASMedia
 included) and drives its ring-0 control channel by polling. There are two connection
@@ -674,14 +681,18 @@ the first tries on real Thunderbolt / USB4 hardware take a log with `/D /S`.
   EHCI / xHCI, and the SMIs are turned off. When the BIOS does not let go, the controller is
   taken anyway. On Intel 7 / 8 / 9 series the EHCI → xHCI port routing is done **after** that.
   When Windows exits or restarts in MS-DOS mode the controllers are handed back.
-* **xHCI:** the register space is mapped with the extended capabilities (Intel: 8000h). After
-  an Intel reset 1 ms is waited, CNR is waited for at start, scratchpad buffers are
-  allocated. Etron EJ168 / EJ188 and Fresco Logic FL1000 / FL1009 have broken streams, so UAS
-  disks use Bulk-Only there. Renesas uPD720201 / 202 cards without a firmware ROM need a
-  firmware loader; the log says so.
-* **EHCI:** the AMD SB600 / SB700 (A12) and VIA VT6212 fixes are applied. The AMD-8111 EHCI
-  (broken) is not used; its ports work through OHCI. Intel's integrated hub (RMH) and the AMD
-  / VIA companion OHCI / UHCI controllers are supported.
+* **486 (this build):** the time base is the 8254 channel 0 (1.193182 MHz, the system
+  timer), which keeps counting with interrupts off; the driver never runs RDTSC and needs no
+  CPUID. PCI configuration uses mechanism #1, which the late 486 chipsets use (UMC 8886 /
+  8881, SiS, Opti, VIA): an early board with only mechanism #2 is not driven. A PCI USB card
+  must be a 5 V or universal card: a 3.3 V-only card does not work in a 486 slot. Only UHCI
+  and OHCI are driven: a USB 2.0 card such as the VIA VT6212 works through its **UHCI
+  companion** at 12 Mbit/s (its EHCI function is left to the BIOS and the xHCI / USB4 /
+  Thunderbolt code is not built in). `/NOEHCI` and `/NOXHCI` are still accepted and do
+  nothing. The 8254 counter is only 16 bits wide (it wraps every
+  55 ms, or every 20 ms under Windows' virtual timer): if the driver goes longer than that
+  without reading it the lost wrap makes its clock run slow, never fast, so a timeout can
+  only last longer, not expire too early.
 * **Interrupts:** an IRQ is used only when no other PCI device uses it and the ELCR shows it
   level triggered (PCI). On shared lines (common on real boards, e.g. the same IRQ as the
   GPU, NVMe or network card) the controller is polled and its INTx output turned off, so
@@ -967,6 +978,23 @@ taken over, class icons, booting from a USB stick, USB CD/DVD).
 
 ## Version history
 
+**486 / USB 1.1 build (18 November 2026)**
+
+Changelog:
+
+- **Pentium / TSC path removed:** the driver always uses the 8254 channel 0 (1.193182 MHz) as its time base, in the DOS core and in the VxDs. The TSC calibration, the `dos: TSC ...` message and the `cb->tsc_khz` handoff are gone (`cb->tsc_khz` is written as 0 for compatibility). No RDTSC instruction remains in `WINUSB.SYS`, `WINUCORE.BIN`, `WINUSB.VXD` or `WINUSB.386`, and a 486 never needs CPUID.
+- **USB 1.1 only:** EHCI, xHCI, NHI / ICM, USB4 / Thunderbolt, PCIe hot plug and the NVMe driver are no longer compiled into WINUSB (`src/build.sh`, `USBSRC`). `usb_start_all()` starts only UHCI (`prog` 00h) and OHCI (10h); EHCI / xHCI / USB4 functions are skipped, and the EHCI chipset fixes (`usb_quirks`), the Intel xHCI port routing (`usb_route_intel`) and the hot-plug controller start (`usb_hotplug_hc`) are gone. `WINF_TBTREE` returns `WINE_NOCORE`; `pcihp.c`, `nvme.c`, `nhi.c`, `icm.c`, `tbt.c`, `ehci.c` and `xhci.c` stay in the repository but are not part of this build.
+- The INFs still match the EHCI / xHCI / USB4 devnodes: the VxD accepts the devnode and does not start the controller, so Device Manager does not put a yellow "!" on the USB 2.0 function of a card. The DOS banner reads "USB 1.1 (UHCI/OHCI)". `/NOEHCI`, `/NOXHCI`, `/NOROUTE`, `/NOTB`, `/NOTBPCIE`, `/NOTBUSB`, `/PCIHP` and `/NVME` are accepted and have no effect.
+- A USB 2.0 card such as the VIA VT6212 is driven through its **UHCI companion** at 12 Mbit/s; high-speed devices fall back to full speed (or are not used). Build size: `WINUCORE.BIN` 177 KB (was 227 KB), `WINUSB.VXD` / `WINUSB.386` 234 KB (was 290 KB).
+- Verified in DOSBox with `cputype=486_slow`, 32 MB: banner, `dos: 486 clock, 8254 timer`, `WINUSB ready: 0 disk(s), 2 unit(s) from C:`, timer interrupts still served (3 INT 1Ch ticks in a busy loop).
+
+**486 patch (17 November 2026)**
+
+Changelog:
+
+- **486 support:** the driver no longer requires a Pentium with a time stamp counter. It executes CPUID leaf 1 only when the processor has CPUID and reports a TSC (EDX bit 4); on a 486 it uses the 8254 channel 0 at 1.193182 MHz, which keeps counting while interrupts are off, both in the DOS core (`WINUCORE.BIN`) and in the VxDs (`WINUSB.VXD`, `WINUSB.386`). No RDTSC instruction is executed on a 486, and the messages "CPU without CPUID / time stamp counter (Pentium or later required)" and the INT 06h RDTSC probe are gone. The driver version stays 1.2. (The next build removed the TSC path altogether.)
+- The 486 path was written for a 486 board with the UMC 8886 chipset and a VIA VT6212 USB 2.0 card under Windows 95 OSR2.5: PCI mechanism #1, OHCI / UHCI full speed, 32 MB of memory. Notes on 5 V PCI slots and `/NOEHCI /POLL` are in "Real hardware notes".
+
 **1.2 (2 November 2026)**
 
 Changelog:
diff --git a/README.md b/README.md
index e60c898..bb89732 100644
--- a/README.md
+++ b/README.md
@@ -1,7 +1,9 @@
-# WINUSB 1.2 — USB, Thunderbolt and touchpad driver for DOS, Windows 1.x / 2.x / 3.x / 95 / 98 / ME
+# WINUSB 1.2 — USB 1.1 (UHCI/OHCI) and touchpad driver for DOS, Windows 1.x / 2.x / 3.x / 95 / 98 / ME
 
-WINUSB is a USB stack for old systems: **UHCI, OHCI, EHCI, xHCI** and **USB4 / Thunderbolt**
-host controllers, USB **keyboards, mice, tablets**, **disks and sticks** (drive letters in
+WINUSB is a USB stack for old systems. **This build is for a 486 with USB 1.1 only:** the
+host controllers are **UHCI and OHCI**, the time base is always the 8254 timer (no Pentium
+TSC path), and the EHCI / xHCI / USB4 / Thunderbolt / NVMe code is not compiled in. It
+drives USB **keyboards, mice, tablets**, **disks and sticks** (drive letters in
 DOS), **CD/DVD drives**, **sound cards** and **cameras**. It also drives the **PS/2 mouse**
 (wheel, 5 buttons) and **notebook touchpads** (USB, I2C, PS/2 and SMBus: two-finger
 scrolling, taps, three-finger swipe back / forward, TrackPoint scrolling).
@@ -12,7 +14,7 @@ together with the others:
 | Package | What it drives |
 |---------|----------------|
 | **WINDISK**  | IDE, SATA AHCI and NVMe disks, IDE/AHCI CD/DVD drives, SD card readers and eMMC |
-| **WINUSB**   | USB host controllers and devices, PS/2 mouse and keyboard, touchpads, USB4 / Thunderbolt |
+| **WINUSB**   | USB 1.1 host controllers (UHCI / OHCI) and devices, PS/2 mouse and keyboard, touchpads |
 | **WINAUDIO** | HD Audio, AC'97 and the Intel audio DSP (SST / SOF), General MIDI synthesizer, Sound Blaster 16 emulation for DOS programs |
 | **WINUDF**   | the UDF file system (DVD, Blu-ray, packet-written CDs, UDF disks), read and write |
 
@@ -22,7 +24,7 @@ together with the others:
 
 | System | WINUSB |
 |--------|------|
-| MS-DOS 5.0 / 6.x | disks, keyboard, mouse (PS/2 path and INT 33h), touchpads, USB CD/DVD (MSCDEX), sound (`AUDTEST /USB`), USB4 / Thunderbolt (NVMe, docks) |
+| MS-DOS 5.0 / 6.x | disks, keyboard, mouse (PS/2 path and INT 33h), touchpads, USB CD/DVD (MSCDEX), sound (`AUDTEST /USB`) |
 | MS-DOS 7.0 / 7.1 / 8.0, FreeDOS | the same; FAT32 partitions on 7.1, 8.0 and FreeDOS; with Windows 95/98/ME installed too (MS-DOS mode, DOS boxes) |
 | Windows 1.0x | USB keyboard, disks (as letters), mouse (WINMOU12.DRV linked in by INSTUSB when Setup chose no mouse; INT 33h) + wheel (cursor-key scrolling) |
 | Windows 2.x (real mode) | USB keyboard, disks (as letters), mouse (WINMOU12.DRV when Setup chose no mouse; INT 33h / "Microsoft Mouse") + wheel (cursor-key scrolling) |
@@ -32,6 +34,13 @@ together with the others:
 | Windows 3.1, WfW 3.11 | everything |
 | Windows 95 / 98 / ME | everything, as Plug and Play devices: `WINUSB.VXD` + the IOS port driver `WINUSB.PDR` (32-bit drive letters), PS/2 keyboard, mouse and touchpads (§3b); Windows 98 / ME: the other USB devices with their own Windows drivers through the WDM bridge `WINUSBW.SYS` (§3c) |
 
+Processor: **486**. This build has no Pentium / TSC path: it always uses the 8254 system
+timer, executes no RDTSC and needs no CPUID (it still runs on a later CPU, just without the
+TSC). Host controllers are USB 1.1 only: UHCI and OHCI.
+The development machine for this build is a 486 with the UMC 8886 chipset, 32 MB of RAM,
+a VIA VT6212 USB 2.0 card (driven through its UHCI companion) and Windows 95 OSR2.5 (see
+"Real hardware notes" in MANUAL.md).
+
 ## Installation
 
 From DOS (not inside Windows 3.x), in `bin\DOS` of this package:
@@ -108,6 +117,22 @@ interface, building from source, tests and known limitations.
 
 ## Version history
 
+**486 / USB 1.1 build (18 November 2026)**
+
+Changelog:
+
+- **Pentium / TSC path removed:** the 8254 channel 0 (1.193182 MHz) is always the time base, in the DOS core and in the VxDs. No RDTSC instruction is left in the binaries and a 486 needs no CPUID; the `cb->tsc_khz` handoff is written as 0. The `dos: TSC ...` message is gone, `dos: 486 clock, 8254 timer` is always printed.
+- **USB 1.1 only:** EHCI, xHCI, NHI / ICM, USB4 / Thunderbolt, PCIe hot plug and NVMe are not compiled into WINUSB (`src/build.sh`, `USBSRC`). Only UHCI and OHCI controllers are started; the EHCI / xHCI / USB4 functions of a card are left to the BIOS, and the INF still matches their devnodes so Device Manager does not show a yellow "!" for them. `WINF_TBTREE` returns `WINE_NOCORE`. `/NOEHCI`, `/NOXHCI`, `/NOROUTE`, `/NOTB*`, `/PCIHP` and `/NVME` are accepted and have no effect.
+- A VIA VT6212 is driven through its **UHCI companion** at 12 Mbit/s. `WINUCORE.BIN` is 177 KB (was 227 KB) and `WINUSB.VXD` / `WINUSB.386` 234 KB (was 290 KB).
+- Verified in DOSBox with `cputype=486_slow`, 32 MB: `dos: 486 clock, 8254 timer`, driver ready, timer interrupts still served.
+
+**486 patch (17 November 2026)**
+
+Changelog:
+
+- **486 support:** the driver no longer requires a Pentium with a time stamp counter. On a 486 it uses the 8254 channel 0 (1.193182 MHz) as its time base, in the DOS core and in the VxDs, and never executes CPUID leaf 1 or RDTSC. The driver version stays 1.2. (The next build removed the TSC path altogether.)
+- Tested setup: 486, UMC 8886 chipset, 32 MB, VIA VT6212 USB 2.0 card, Windows 95 OSR2.5 (notes on 5 V PCI slots and `/NOEHCI /POLL` in MANUAL.md).
+
 **1.2 (2 November 2026)**
 
 Changelog:
diff --git a/src/build.sh b/src/build.sh
old mode 100644
new mode 100755
index 7f57a81..abb2e9e
--- a/src/build.sh
+++ b/src/build.sh
@@ -29,7 +29,9 @@ FWSRC=$SRC/firmware
 
 COMMON="winlib pci acpi blk corent"
 DISKSRC="ide ahci nvme cdrom sdhci"
-USBSRC="usb usbwdm uhci ohci ehci xhci hub hid ptp ps2tp kbc smbtp i2c dwi2c gpio msc uaudio uvc aeng synth nvme nhi tbt icm pcihp cdrom"
+# WINUSB for a 486: USB 1.1 only (UHCI and OHCI). No EHCI, xHCI, USB4, Thunderbolt or PCI
+# hot plug, so no NVMe either (it came with the Thunderbolt tunnels).
+USBSRC="usb usbwdm uhci ohci hub hid ptp ps2tp kbc smbtp i2c dwi2c gpio msc uaudio uvc aeng synth cdrom"
 AUDSRC="aeng synth sbemu opl3 hda afunc ac97 es137x emu10k dsp dspipc4 dspipc3 dspdev dspcdc dspsst nhlt dwi2c sdw sdwlnk sdwstm sdwadv sdwrt71 sdwrt7l sdwamp sdwcs sdwmisc gpio cdces16 cdces26 cdcrt82 cdcrt10 cdcrt56 cdcrt63 cdcmax cdcda72 cdcnau cdccs42 cdctas cdcssm cdccx72 cdcm90 cdcrt86"
 
 # build_pkg <name> <core files> <SYS name> <BIN name> <386 name> <C define> <NASM define> <Plug and Play files>
@@ -90,7 +92,7 @@ build_pkg() {
     echo "option nodefaultlibs, quiet, offset=0, map=$o/vxd/vxd.map"
     echo "library $WATCOM/lib386/dos/clib3r.lib"
     case $pkg in
-      usb) echo "option description 'WINUSB USB, Thunderbolt and touchpad driver for Windows 3.x and 95/98/ME'" ;;
+      usb) echo "option description 'WINUSB USB 1.1 (UHCI/OHCI) and touchpad driver for Windows 3.x and 95/98/ME'" ;;
       audio) echo "option description 'WINAUDIO HD Audio, AC97 and Intel DSP sound driver for Windows 3.x and 95/98/ME'" ;;
       *) echo "option description 'WINDISK IDE, AHCI, NVMe and SD/eMMC disk driver for Windows 3.x and 95/98/ME'" ;;
     esac
diff --git a/src/core/aeng.c b/src/core/aeng.c
index 59d1723..4158ec4 100644
--- a/src/core/aeng.c
+++ b/src/core/aeng.c
@@ -47,7 +47,6 @@ static struct astream streams[MAXSTREAM];
 static s32 acc[CHUNK * 2];
 static s16 tin[MAXIN * 2];
 static s16 tout[CHUNK * 4 * 2];
-static int flush_mode;              /* 0 unknown, 1 clflush, 2 wbinvd */
 static int synth_dev = -1;          /* device the synthesizer plays on */
 static int rt_dev = -1;             /* device of the internal streams */
 static u8 lowlat;                   /* DOS: serviced often (RTC), short latency */
@@ -364,15 +363,12 @@ int adev_count(void)
 
 /* ---------------------------------------------------------------- DMA coherency */
 
+/* 486: write back and invalidate the whole cache before the device reads the buffer */
 void aeng_flush_dma(void *p, u32 n)
 {
-    u8 *a = (u8 *)((u32)p & ~31UL), *e = (u8 *)p + n;
-    if (!flush_mode) flush_mode = (cpu_features() & (1UL << 19)) ? 1 : 2;
-    if (flush_mode == 2) {
-        cpu_wbinvd();
-        return;
-    }
-    for (; a < e; a += 32) cpu_clflush(a);
+    (void)p;
+    (void)n;
+    cpu_wbinvd();
 }
 
 /* ---------------------------------------------------------------- playback */
diff --git a/src/core/core.h b/src/core/core.h
index 0b157d3..d27aa60 100644
--- a/src/core/core.h
+++ b/src/core/core.h
@@ -41,7 +41,7 @@ void irq_restore(u32 f);
 #pragma aux irq_restore = "push eax" "popfd" parm [eax] modify exact [];
 void cpu_pause(void);
 #pragma aux cpu_pause = "db 0F3h, 90h" modify exact [];
-u32 cpu_features(void);         /* CPUID 1 EDX (0 without CPUID or leaf 1: Vortex86 DX ...) */
+u32 cpu_features(void);         /* CPUID 1 EDX (0 without CPUID or leaf 1) */
 #pragma aux cpu_features = "pushfd" "pop eax" "mov ecx,eax" "xor eax,200000h" "push eax" "popfd" "pushfd" "pop eax" \
     "push ecx" "popfd" "xor eax,ecx" "test eax,200000h" "jz n" \
     "xor eax,eax" "cpuid" "test eax,eax" "jz n" "mov eax,1" "cpuid" "mov eax,edx" "jmp x" \
@@ -50,8 +50,6 @@ u32 cpu_rdmsr(u32 msr);          /* low dword of a model specific register */
 #pragma aux cpu_rdmsr = "db 0Fh, 32h" parm [ecx] value [eax] modify exact [eax edx];
 void cpu_wbinvd(void);
 #pragma aux cpu_wbinvd = "wbinvd" modify exact [];
-void cpu_clflush(void *p);
-#pragma aux cpu_clflush = "db 0Fh, 0AEh, 38h" parm [eax] modify exact [];
 
 #define RD32(p) (*(volatile u32 *)(p))
 #define WR32(p, v) (*(volatile u32 *)(p) = (u32)(v))
diff --git a/src/core/corent.c b/src/core/corent.c
index ad1cad0..054995d 100644
--- a/src/core/corent.c
+++ b/src/core/corent.c
@@ -26,14 +26,6 @@ void nvme_resume(void);
 void ahci_resume(void);
 int usb_api(struct winapireq *r, u8 *buf);
 int uvc_api(struct winapireq *r, u8 *buf);
-void tbt_start(struct pcidev *list, int n);     /* tbt.c: Thunderbolt / USB4 hosts */
-void tbt_poll(void);
-void tbt_shutdown(void);
-int tbt_api_tree(void *buf, u32 len, u32 *retlen);
-void pcihp_boot(void);
-int nvme_probe_hot(struct pcidev *pd, int removable);
-void nvme_remove(u32 bdf);
-int usb_hotplug_hc(struct pcidev *p);
 void usb_hotunplug_hc(u32 bdf);
 void usb_pci_list(struct pcidev *l, int n);
 
@@ -305,8 +297,6 @@ int core_init(struct core_params *p)
         usb_start_all(pcis, npci);
         i2c_start(pcis, npci);              /* HID over I2C touchpads */
         core_flags |= CF_I2C;
-        tbt_start(pcis, npci);              /* Thunderbolt / USB4: tunnels, NVMe and xHCI behind them */
-        pcihp_boot();
         if (plat_mode == PM_DOS && cb->nunits == 0 && !(cb->opts2 & OPT2_NODISK)) usb_settle(3000);
     }
 #endif
@@ -382,18 +372,11 @@ int core_pnp_start(const u32 *bdfs, int n)
     if (!m) return 0;
 #ifdef WIN_USB
     {
-        int husb = 0, hi2c = 0, hnhi = 0;
+        int husb = 0, hi2c = 0;
         for (i = 0; i < m; i++) {
             struct pcidev *d = &sub[i];
             if (d->cls == 0x0C && d->sub == 0x03) husb++;
             else if (d->cls == 0x0C && d->sub == 0x80) hi2c++;
-            else if (d->cls == 0x01 && d->sub == 0x08 && d->prog == 0x02) {
-                /* the Configuration Manager gave us this controller: the BIOS keeps nothing */
-                u32 save = cb->opts;
-                cb->opts |= OPT_NVME;
-                if (nvme_probe_hot(d, 0) == 0) started++;
-                cb->opts = save;
-            } else hnhi++;
         }
         if (husb) {
             usb_pci_list(pcis, npci);
@@ -407,13 +390,6 @@ int core_pnp_start(const u32 *bdfs, int n)
             i2c_start(sub, m);
             started += hi2c;
         }
-        if (hnhi) {
-            /* the hot-plug code wants the PCI bridges too */
-            for (i = 0; i < npci && m < (int)ARRAY_SIZE(sub); i++)
-                if (pcis[i].cls == 6) sub[m++] = pcis[i];
-            tbt_start(sub, m);
-            started += hnhi;
-        }
     }
 #elif defined(WIN_DISK)
     for (i = 0; i < m; i++) {
@@ -469,8 +445,6 @@ void core_pnp_stop(u32 bdf)
 #ifdef WIN_USB
     if (d->cls == 0x0C && d->sub == 0x03) usb_hotunplug_hc(bdf);
     else if (d->cls == 0x0C && d->sub == 0x80) i2c_shutdown();
-    else if (d->cls == 0x01 && d->sub == 0x08) nvme_remove(bdf);
-    else tbt_shutdown();
 #elif defined(WIN_DISK)
     if (d->cls == 1 && d->sub == 1) ide_remove(bdf);
     else if (d->cls == 1 && d->sub == 8) nvme_remove(bdf);
@@ -549,7 +523,6 @@ void core_poll(void)
 #ifdef WIN_USB
     if (core_flags & CF_USB) {
         usb_poll();
-        tbt_poll();
     }
     if (core_flags & CF_I2C) i2c_poll();
     smbtp_poll();
@@ -584,11 +557,9 @@ void core_shutdown(int how)
     if (core_flags & CF_AUDIO) aeng_shutdown();
     if (core_flags & CF_I2C) i2c_shutdown();
     if (core_flags & CF_USB) {
-        tbt_shutdown();
         usb_shutdown();
     }
     blk_flush_all();
-    nvme_shutdown();
 #elif defined(WIN_AUDIO)
     if (core_flags & CF_AUDIO) aeng_shutdown();
     dsp_shutdown_all();
@@ -621,8 +592,6 @@ void core_resume(void)
         usb_start_all(pcis, npci);
         i2c_start(pcis, npci);              /* HID over I2C touchpads */
         core_flags |= CF_I2C;
-        nvme_resume();
-        tbt_start(pcis, npci);
     }
 #endif
 }
@@ -779,9 +748,8 @@ int core_api(struct winapireq *r)
         if (!(core_flags & CF_USB)) return WINE_NOCORE;
         return usb_api(r, buf);
     case WINF_TBTREE:
-        if (!(core_flags & CF_USB)) return WINE_NOCORE;
-        if (!buf) return WINE_SMALL;
-        return tbt_api_tree(buf, r->buflen, &r->retlen);
+        /* no Thunderbolt / USB4 in this build */
+        return WINE_NOCORE;
     case WINF_CAM_DEVS:
     case WINF_CAM_MODES:
     case WINF_CAM_START:
diff --git a/src/core/pci.c b/src/core/pci.c
index 34302b4..980af97 100644
--- a/src/core/pci.c
+++ b/src/core/pci.c
@@ -308,7 +308,8 @@ static void collect_used(int skipbus, int skipdev, int skipfn, u32 *holelo, u32
         }
     }
     if (((id0 & 0xFFFF) == 0x1022 || (id0 & 0xFFFF) == 0x1D94) && (cpu_features() & 0x20)) {
-        /* AMD (and Hygon) K8 and later: the PCI hole starts at TOP_MEM */
+        /* AMD (and Hygon) K8 and later: the PCI hole starts at TOP_MEM. On a 486 the
+           feature bit is 0 (cpu_features tests the CPUID ID bit first), so no RDMSR here. */
         u32 tom = cpu_rdmsr(0xC001001AUL) & 0xFF800000UL;
         if (tom >= 0x10000000UL && tom < 0xF0000000UL) *holelo = tom;
     }
diff --git a/src/core/usb.c b/src/core/usb.c
index 0c1c176..7e99acb 100644
--- a/src/core/usb.c
+++ b/src/core/usb.c
@@ -91,76 +91,14 @@ void *usb_map(u32 phys, u32 len)
 
 static const u32 type_opt[4] = { OPT_NOUHCI, OPT_NOOHCI, OPT_NOEHCI, OPT_NOXHCI };
 
-/* controllers that are not used at all */
+/* controllers that are not used at all. USB 1.1 only: UHCI (prog 00h) and OHCI (10h) */
 static int usb_skip(struct pcidev *p)
 {
-    if (p->cls != 0x0C || p->sub != 0x03 || (p->prog & 0x0F) || p->prog > 0x30) return 1;
+    if (p->cls != 0x0C || p->sub != 0x03 || (p->prog & 0x0F) || p->prog > 0x10) return 1;
     if (cb->opts & type_opt[p->prog >> 4]) return 1;
-    /* AMD-8111 EHCI does not work (AMD erratum); its OHCI companions handle the ports */
-    if (p->vendor == 0x1022 && p->device == 0x7463) return 1;
     return 0;
 }
 
-static struct pcidev *find_pci(struct pcidev *list, int n, u16 ven, u16 dev)
-{
-    int i;
-    for (i = 0; i < n; i++)
-        if (list[i].vendor == ven && list[i].device == dev) return &list[i];
-    return NULL;
-}
-
-/* chipset fixes applied before any controller is touched */
-static void usb_quirks(struct pcidev *list, int n)
-{
-    int i;
-    for (i = 0; i < n; i++) {
-        struct pcidev *p = &list[i];
-        u8 v;
-        if (usb_skip(p) || p->prog != 0x20) continue;
-        /* ATI/AMD SB600 and SB700 A12: EHCI stops responding unless "disable async park" is set */
-        if (p->vendor == 0x1002 && (p->device == 0x4386 || p->device == 0x4396)) {
-            struct pcidev *sm = find_pci(list, n, 0x1002, 0x4385);
-            u8 rev = sm ? (u8)pci_rd8(sm->bus, sm->dev, sm->fn, 8) : 0;
-            if (p->device == 0x4386 || rev == 0x3B) {
-                v = (u8)pci_rd8(p->bus, p->dev, p->fn, 0x53);
-                pci_wr8(p->bus, p->dev, p->fn, 0x53, (u8)(v | 0x08));
-                kprintf("usb: AMD SB600/SB700 EHCI fix applied\n");
-            }
-        }
-        /* VIA VT6212: no async schedule park */
-        if (p->vendor == 0x1106 && p->device == 0x3104 && (pci_rd8(p->bus, p->dev, p->fn, 8) & 0xF0) == 0x60) {
-            v = (u8)pci_rd8(p->bus, p->dev, p->fn, 0x4B);
-            if (!(v & 0x20)) pci_wr8(p->bus, p->dev, p->fn, 0x4B, (u8)(v | 0x20));
-        }
-    }
-}
-
-/* Intel 7/8/9-series and some SoCs: route the switchable ports from EHCI to xHCI. Must run
-   after the BIOS handed both controllers over. */
-static void usb_route_intel(struct pcidev *list, int n)
-{
-    int i;
-    for (i = 0; i < n; i++) {
-        struct pcidev *p = &list[i];
-        u16 d = p->device;
-        u32 m;
-        if (p->vendor != 0x8086 || p->cls != 0x0C || p->sub != 0x03 || p->prog != 0x30) continue;
-        if (d != 0x1E31 && d != 0x8C31 && d != 0x9C31 && d != 0x8CB1 && d != 0x9CB1 && d != 0x8D31 && d != 0x0F35)
-            continue;
-        if (cb->opts & (OPT_NOXHCI | OPT_NOROUTE)) {
-            kprintf("usb: Intel xHCI port routing left as set by the BIOS: USB2 %08lx\n",
-                    pci_rd32(p->bus, p->dev, p->fn, 0xD0));
-            continue;
-        }
-        m = pci_rd32(p->bus, p->dev, p->fn, 0xDC);
-        pci_wr32(p->bus, p->dev, p->fn, 0xD8, m);
-        m = pci_rd32(p->bus, p->dev, p->fn, 0xD4);
-        pci_wr32(p->bus, p->dev, p->fn, 0xD0, m);
-        kprintf("usb: Intel xHCI port routing: USB3 %08lx USB2 %08lx\n",
-                pci_rd32(p->bus, p->dev, p->fn, 0xD8), pci_rd32(p->bus, p->dev, p->fn, 0xD0));
-    }
-}
-
 static struct pcidev *plist;
 static int plist_n, plist_fixed;
 
@@ -278,8 +216,8 @@ static void find_shared_irqs(struct pcidev *list, int n)
     }
 }
 
-/* All controllers: chipset fixes, take every controller from the BIOS (legacy USB / SMM),
-   port routing, then start the drivers. */
+/* All controllers: take every controller from the BIOS (legacy USB / SMM), then start the
+   drivers. USB 1.1 only: UHCI and OHCI (an EHCI companion is left to the BIOS / not used). */
 void usb_start_all(struct pcidev *list, int n)
 {
     int i;
@@ -287,48 +225,26 @@ void usb_start_all(struct pcidev *list, int n)
         plist = list;
         plist_n = n;
     }
-    usb_quirks(list, n);
     for (i = 0; i < n; i++) {
         struct pcidev *p = &list[i];
         if (usb_skip(p)) continue;
         kprintf("usb: %02x:%02x.%u %04x:%04x %s, BIOS handoff\n", p->bus, p->dev, p->fn, p->vendor, p->device,
-                p->prog == 0x30 ? "xHCI" : p->prog == 0x20 ? "EHCI" : p->prog == 0x10 ? "OHCI" : "UHCI");
-        switch (p->prog) {
-        case 0x00: uhci_early(p); break;
-        case 0x10: ohci_early(p); break;
-        case 0x20: ehci_early(p); break;
-        case 0x30: xhci_early(p); break;
-        }
+                p->prog == 0x10 ? "OHCI" : "UHCI");
+        if (p->prog == 0x10) ohci_early(p);
+        else uhci_early(p);
     }
-    usb_route_intel(list, n);
     for (i = 0; i < n; i++) {
         struct pcidev *p = &list[i];
         int r = -1;
         if (usb_skip(p)) continue;
         kprintf("usb: starting %02x:%02x.%u\n", p->bus, p->dev, p->fn);
-        switch (p->prog) {
-        case 0x00: r = uhci_attach(p); break;
-        case 0x10: r = ohci_attach(p); break;
-        case 0x20: r = ehci_attach(p); break;
-        case 0x30: r = xhci_attach(p); break;
-        }
+        if (p->prog == 0x10) r = ohci_attach(p);
+        else r = uhci_attach(p);
         if (r) kprintf("usb: %02x:%02x.%u not usable\n", p->bus, p->dev, p->fn);
     }
     find_shared_irqs(list, n);
 }
 
-/* an xHCI controller that arrived through a Thunderbolt / USB4 tunnel after boot. It is
-   polled: the real-mode interrupt table was built at boot and cannot grow. */
-int usb_hotplug_hc(struct pcidev *p)
-{
-    if (usb_skip(p) || p->prog != 0x30) return -1;
-    p->irq = 0;
-    xhci_early(p);
-    if (xhci_attach(p)) return -1;
-    kprintf("usb: %s started (polled)\n", hcs[nhc - 1]->name);
-    return 0;
-}
-
 /* the controller at bdf vanished: its devices are gone, its root hub leaves the list */
 void usb_hotunplug_hc(u32 bdf)
 {
diff --git a/src/core/usb.h b/src/core/usb.h
index 6f7463d..741adbb 100644
--- a/src/core/usb.h
+++ b/src/core/usb.h
@@ -264,15 +264,11 @@ void usb_iso_stop(struct usb_iso *s);
 void usb_iso_late(struct usb_iso *s);
 int usb_set_interface(struct usb_dev *d, int ifnum, int alt);
 
-/* host controller drivers */
+/* host controller drivers: USB 1.1 only */
 int uhci_attach(struct pcidev *p);
 int ohci_attach(struct pcidev *p);
-int ehci_attach(struct pcidev *p);
-int xhci_attach(struct pcidev *p);
 void uhci_early(struct pcidev *p);
 void ohci_early(struct pcidev *p);
-void ehci_early(struct pcidev *p);
-void xhci_early(struct pcidev *p);
 void *usb_map(u32 phys, u32 len);
 void usb_irq_setup(struct usb_hc *hc);
 
diff --git a/src/dos/platdos.c b/src/dos/platdos.c
index d4ada37..9dc54d3 100644
--- a/src/dos/platdos.c
+++ b/src/dos/platdos.c
@@ -13,19 +13,19 @@ u32 plat_mode = PM_DOS;
 
 void core_resume(void);
 
-static u32 tsc_per_ms, tsc_per_us;
-static u64 tsc_base;
 static u32 ms_base;
+/* 486: no time stamp counter. The 8254 channel 0 (the system timer, 1.193182 MHz) is the
+   time base; it keeps counting while interrupts are off. */
+static u16 pit_last;
+static u64 pit_acc;
+static int pit_shift;                   /* square wave: the latched count moves by 2 per clock */
+#define PIT_HZ 1193182UL
 static int mmio_next;
 static u16 com_port;
 static s32 m_dx, m_dy, m_dz;
 static u32 m_buttons, m_last_buttons;
 static int m_dirty;
 
-u32 rdtsc_lo(void);
-#pragma aux rdtsc_lo = 0x0F 0x31 value [eax] modify exact [eax edx];
-u64 rdtsc64(void);
-#pragma aux rdtsc64 = 0x0F 0x31 value [edx eax] modify exact [eax edx];
 void reload_cr3(void);
 #pragma aux reload_cr3 = "mov eax,cr3" "mov cr3,eax" modify exact [eax];
 
@@ -109,17 +109,63 @@ static u32 bios_ticks(void)
     return *(volatile u32 *)0x46C;
 }
 
-/* milliseconds from the TSC. The BIOS tick count is not usable: timer interrupts are
-   lost while the core runs with interrupts disabled. */
+static u16 pit0_raw(void)
+{
+    u8 lo, hi;
+    outb(0x43, 0x00);
+    lo = inb(0x40);
+    hi = inb(0x40);
+    return (u16)(lo | (hi << 8));
+}
+
+/* BIOS channel 0 is mode 3 (square wave): the latched count moves by 2 per 1.193 MHz clock
+   and its low bit is 0. A DOS extender or Windows' VTD reprograms it to mode 2, where it
+   moves by 1. Sample the low bit to tell the two apart (interrupts off). */
+static void pit_detect(void)
+{
+    int i;
+    u8 odd = 0;
+    for (i = 0; i < 16; i++) odd |= (u8)(pit0_raw() & 1);
+    pit_shift = odd ? 0 : 1;
+}
+
+/* 8254 channel 0 as a free-running counter. The count goes down at 1.193182 MHz and
+   wraps every 55 ms; each read adds the elapsed counts to a 64-bit total. Reading the
+   latch does not disturb the count (the BIOS / EMM386 only latch it to update their
+   tick counters). */
+static void pit_clock_init(void)
+{
+    u32 f = irq_save();
+    pit_detect();
+    pit_acc = 0;
+    pit_last = pit0_raw();
+    irq_restore(f);
+}
+
+/* the counter is read from the timer interrupt too (INT 08h polls the core): the update
+   of pit_acc/pit_last must not be split by it */
+static u64 pit_ticks(void)
+{
+    u32 f = irq_save();
+    u16 cur = pit0_raw();
+    pit_acc += (u16)(pit_last - cur) >> pit_shift;
+    pit_last = cur;
+    irq_restore(f);
+    return pit_acc;
+}
+
+/* milliseconds. The BIOS tick count is not usable: timer interrupts are lost while the
+   core runs with interrupts disabled; the 8254 keeps counting. */
 u32 plat_ms(void)
 {
-    return ms_base + (u32)((rdtsc64() - tsc_base) / tsc_per_ms);
+    return ms_base + (u32)(pit_ticks() / (PIT_HZ / 1000UL));
 }
 
 void plat_udelay(u32 us)
 {
-    u32 t0 = rdtsc_lo(), want = us * tsc_per_us;
-    while (rdtsc_lo() - t0 < want) cpu_pause();
+    u64 t0 = pit_ticks();
+    u64 want = ((u64)us * PIT_HZ + 999999UL) / 1000000UL;
+    while (pit_ticks() - t0 < want) cpu_pause();
 }
 
 /* mappings already made are reused (the core probes the hardware again after Windows) */
@@ -651,52 +697,6 @@ void plat_unit_changed(int unit)
     (void)unit;
 }
 
-/* PIT channel 0 count (latched) */
-static u16 pit0(void)
-{
-    u8 lo, hi;
-    outb(0x43, 0x00);
-    lo = inb(0x40);
-    hi = inb(0x40);
-    return (u16)(lo | (hi << 8));
-}
-
-/* TSC calibration against PIT channel 2 (10 ms one-shot). Where its output never shows in
-   port 61h, channel 0 (the timer tick, always running) is counted instead. */
-static void calibrate(void)
-{
-    u32 t0, t1, n = 0;
-    u8 v = inb(0x61);
-    outb(0x61, (u8)((v & ~0x02) | 0x01));
-    outb(0x43, 0xB0);                   /* ch2, lobyte/hibyte, mode 0 */
-    outb(0x42, (u8)(11932 & 0xFF));
-    outb(0x42, (u8)(11932 >> 8));
-    t0 = rdtsc_lo();
-    while (!(inb(0x61) & 0x20) && ++n < 500000UL) ;
-    t1 = rdtsc_lo();
-    outb(0x61, v);
-    if (n >= 500000UL) {
-        u32 clocks = 0;
-        u16 prev, cur;
-        int sq;
-        outb(0x43, 0xE2);               /* read back the status of channel 0: its mode */
-        sq = ((inb(0x40) >> 1) & 3) == 3;     /* square wave: two counts per clock */
-        prev = pit0();
-        t0 = rdtsc_lo();
-        for (n = 0; clocks < 11932UL && n < 5000000UL; n++) {
-            cur = pit0();
-            clocks += (u16)(prev - cur) >> sq;
-            prev = cur;
-        }
-        t1 = rdtsc_lo();
-        if (clocks) t1 = t0 + (u32)(((u64)(t1 - t0) * 11932UL) / clocks);
-    }
-    tsc_per_ms = (t1 - t0) / 10;
-    tsc_per_us = tsc_per_ms / 1000;
-    if (!tsc_per_ms) tsc_per_ms = 1;
-    if (!tsc_per_us) tsc_per_us = 1;
-}
-
 static void session(void)
 {
 }
@@ -719,7 +719,7 @@ static void session_end(void)
 
 u32 plat_us(void)
 {
-    return (u32)((rdtsc64() - tsc_base) / tsc_per_us);
+    return (u32)(pit_ticks() * 1000000ULL / PIT_HZ);
 }
 
 /* the DMA addresses of a real-mode program are its linear addresses */
@@ -799,13 +799,13 @@ u32 __cdecl ent_init(struct core_params *p)
         outb(0x3FB, 0x03); outb(0x3FC, 0x03); outb(0x3FA, 0xC7);
     }
     scr_on = (c->opts & OPT_SCREEN) != 0;
-    calibrate();
-    tsc_base = rdtsc64();
+    /* 486 only: the 8254 channel 0 is the time base (no CPUID, no RDTSC) */
+    pit_clock_init();
     ms_base = bios_ticks() * 55UL;
     session();
-    c->tsc_khz = tsc_per_ms;
+    c->tsc_khz = 0;
     r = (u32)core_init(p);
-    kprintf("dos: TSC %lu kHz\n", tsc_per_ms);
+    kprintf("dos: 486 clock, 8254 timer\n");
 #ifdef WIN_USB
     if (!r) aux_start();
 #endif
@@ -922,6 +922,13 @@ u32 __cdecl ent_shutdown(u32 how)
 u32 __cdecl ent_resume(u32 arg)
 {
     (void)arg;
+    /* back from Windows: its virtual timer may have left channel 0 in another mode */
+    {
+        u32 f = irq_save();
+        pit_detect();
+        pit_last = pit0_raw();
+        irq_restore(f);
+    }
     session();
     core_resume();
 #ifdef WIN_USB
diff --git a/src/dos/winstor.asm b/src/dos/winstor.asm
index b8d9e5f..693b8e5 100644
--- a/src/dos/winstor.asm
+++ b/src/dos/winstor.asm
@@ -16,7 +16,7 @@
 %ifdef PKG_USB
 %define DRVNAME         'WINUSB'
 %define HDRNAME         'WINUSB '
-%define BANNER          'WINUSB 1.2 - USB, Thunderbolt, touchpad - DOS, Windows 1.x/2.x/3.x/95/98/ME'
+%define BANNER          'WINUSB 1.2 - USB 1.1 (UHCI/OHCI), touchpad - DOS, Windows 1.x/2.x/3.x/95/98/ME'
 %define COREFILE        'WINUCORE.BIN'
 %define VXDFILE         'WINUSB.386'
 %define DOSACTIVE       'USB active in DOS / standard mode'
@@ -3471,7 +3471,6 @@ xm_do           dd 0
 
 msg_banner      db BANNER, 13, 10, '$'
 msg_no386       db DRVNAME, ': 386 or later required', 13, 10, '$'
-msg_notsc       db DRVNAME, ': CPU without CPUID / time stamp counter (Pentium or later required)', 13, 10, '$'
 msg_noxms       db DRVNAME, ': XMS driver (HIMEM.SYS) not loaded', 13, 10, '$'
 msg_noemb       db DRVNAME, ': cannot allocate extended memory', 13, 10, '$'
 msg_nofile      db DRVNAME, ': cannot read $'
@@ -4095,30 +4094,8 @@ do_init:
         call print
         jmp init_fail
 .is386:
-        ; CPUID / TSC
-        pushfd
-        pop eax
-        mov ecx, eax
-        xor eax, 200000h
-        push eax
-        popfd
-        pushfd
-        pop eax
-        push ecx
-        popfd
-        xor eax, ecx
-        test eax, 200000h
-        jz .probe                       ; no CPUID (Vortex86 DX / MX): try the TSC itself
-        mov eax, 1
-        cpuid
-        test dl, 10h
-        jnz .tscok
-.probe: call tsc_probe                  ; CPUs that have a TSC without CPUID or its flag (Vortex86)
-        jnc .tscok
-.notsc: mov dx, msg_notsc
-        call print
-        jmp init_fail
-.tscok:
+        ; 486 build: the 32-bit core always uses the 8254 channel 0 (platdos.c); no CPUID
+        ; and no RDTSC are needed.
         ; XMS
         mov ax, 4300h
         int 2Fh
@@ -5602,54 +5579,6 @@ psp_path:
         stc
         ret
 
-; RDTSC works on this CPU (some x86 SoCs, e.g. Vortex86, have a time stamp counter but do
-; not report it in CPUID): CF clear when it runs and counts. An invalid opcode exception is
-; caught through INT 06h (V86 monitors reflect it there).
-tsc_ud          db 0
-tsc_old06       dd 0
-tsc_trap:
-        push bp
-        mov bp, sp
-        add word [bp+2], 2              ; skip RDTSC
-        mov byte [cs:tsc_ud], 1
-        pop bp
-        iret
-tsc_probe:
-        pushad
-        push es
-        xor ax, ax
-        mov es, ax
-        cli
-        mov eax, [es:6*4]
-        mov [tsc_old06], eax
-        mov word [es:6*4], tsc_trap
-        mov [es:6*4+2], cs
-        sti
-        mov byte [tsc_ud], 0
-        xor eax, eax
-        rdtsc
-        mov ebx, eax
-        mov cx, 1000
-.dl:    in al, 80h
-        loop .dl
-        xor eax, eax
-        rdtsc
-        cli
-        mov edx, [tsc_old06]
-        mov [es:6*4], edx
-        sti
-        pop es
-        cmp byte [tsc_ud], 0
-        jne .no
-        cmp eax, ebx
-        je .no
-        popad
-        clc
-        ret
-.no:    popad
-        stc
-        ret
-
 %ifndef PKG_DISK
 ; The saved mixer settings (AUDTEST MIX writes them): <driver directory>\WINAUDIO.VOL
 ; (WINUSB.VOL for the USB Audio devices of WINUSB), an array of struct winvolrec the core
diff --git a/src/tools/wininfo.c b/src/tools/wininfo.c
index 329889a..11c833e 100644
--- a/src/tools/wininfo.c
+++ b/src/tools/wininfo.c
@@ -258,8 +258,8 @@ static int cameras(int mode, const char *file)
 static void usage(void)
 {
     printf("WININFO [/B] [/C [mode file]] [/D id] [/E id] [/L] [/LU] [/P] [/T] [/U]\n"
-           "  (none)  status, disks, drive letters, USB tree, Thunderbolt / USB4\n"
-           "  /B      Thunderbolt / USB4 host, routers, every adapter and tunnel\n"
+           "  (none)  status, disks, drive letters, USB tree\n"
+           "  /B      Thunderbolt / USB4 host (not in the 486 / USB 1.1 build)\n"
            "  /T      USB tree with all ports\n"
            "  /D id   descriptors of USB device <id>\n"
            "  /E id   safe removal of USB storage device <id>\n"
@@ -322,8 +322,8 @@ static void show_tbt(int verbose)
     struct wintbnode __far *nd = (struct wintbnode __far *)big;
     int n, i, r;
     r = call_api(WINF_TBTREE, 0, 0, 0, big, BIGSZ);
-    if (r == WINE_NODEV) {
-        if (verbose) printf("No Thunderbolt / USB4 host interface found (or /NOTB).\n");
+    if (r == WINE_NODEV || r == WINE_NOCORE) {
+        if (verbose) printf("No Thunderbolt / USB4 support in this build.\n");
         return;
     }
     if (r != WINE_OK) {
diff --git a/src/vxd/platvxd.c b/src/vxd/platvxd.c
index 38eb0ae..607a211 100644
--- a/src/vxd/platvxd.c
+++ b/src/vxd/platvxd.c
@@ -16,8 +16,6 @@ extern void __cdecl vmm_exec_int(u32 n, struct crs *c);
 extern void __cdecl vmm_save_client(void *buf, struct crs *c);
 extern void __cdecl vmm_restore_client(void *buf, struct crs *c);
 extern void __cdecl vtd_min_period(u32 ms);
-extern u32 __cdecl cpu_rdtsc_lo(void);
-extern u64 __cdecl cpu_rdtsc64(void);
 extern u32 __cdecl vmm_hook_v86_int(u32 n, void *f);
 extern u32 __cdecl vmm_profile_bool(const char *key, u32 def);
 extern const char * __cdecl vmm_profile_string(const char *section, const char *key, const char *def);
@@ -36,7 +34,6 @@ int ds_api_devnode(struct winapireq *r);       /* dsvxd.c */
 
 static u32 cb_far;              /* real-mode seg:off of the control block */
 static u32 sysvm, cur_high;
-static u32 tsc_per_us;
 static int started;
 static volatile u32 ev_pending;
 #define EV_POLL  1
@@ -106,25 +103,61 @@ void plat_putc(char c)
     }
 }
 
-static u64 tsc_base;
-static u32 ms_base, tsc_per_ms;
+static u32 ms_base;
+/* 486: no time stamp counter. The 8254 channel 0 is the time base; it runs also while
+   interrupts are disabled (a critical section), where VMM system time stands still. */
+static u16 pit_last;
+static u64 pit_acc;
+static int pit_shift;                   /* square wave: the latched count moves by 2 per clock */
+static int time_ready;
+#define PIT_HZ 1193182UL
 
-/* TSC once calibrated: VMM system time does not advance while interrupts are disabled
-   (BlockDev commands run that way) */
+/* 8254 channel 0, latched; the count goes down at 1.193182 MHz and wraps every 55 ms */
+static u16 pit0_raw(void)
+{
+    u8 lo, hi;
+    outb(0x43, 0x00);
+    lo = inb(0x40);
+    hi = inb(0x40);
+    return (u16)(lo | (hi << 8));
+}
+
+static u16 pit0(void)
+{
+    u32 f = irq_save();
+    u16 v = pit0_raw();
+    irq_restore(f);
+    return v;
+}
+
+static u64 pit_ticks(void)
+{
+    u32 f = irq_save();
+    u16 cur = pit0_raw();
+    pit_acc += (u16)(pit_last - cur) >> pit_shift;
+    pit_last = cur;
+    irq_restore(f);
+    return pit_acc;
+}
+
+/* 8254 channel 0: it runs also while interrupts are disabled (a critical section), where
+   VMM system time stands still (BlockDev commands run that way) */
 u32 plat_ms(void)
 {
-    if (!tsc_per_ms) return vmm_system_time();
-    return ms_base + (u32)((cpu_rdtsc64() - tsc_base) / tsc_per_ms);
+    if (!time_ready) return vmm_system_time();
+    return ms_base + (u32)(pit_ticks() / (PIT_HZ / 1000UL));
 }
 
 void plat_udelay(u32 us)
 {
-    if (tsc_per_us) {
-        u32 t0 = cpu_rdtsc_lo(), want = us * tsc_per_us;
-        while (cpu_rdtsc_lo() - t0 < want) cpu_pause();
-    } else {
+    u64 t0, want;
+    if (!time_ready) {
         while (us--) inb(0x80);
+        return;
     }
+    t0 = pit_ticks();
+    want = ((u64)us * PIT_HZ + 999999UL) / 1000000UL;
+    while (pit_ticks() - t0 < want) cpu_pause();
 }
 
 void *plat_mmio(u32 phys, u32 len)
@@ -576,20 +609,21 @@ void __cdecl vxd_pmapi(u32 vm, struct crs *c)
     }
 }
 
-static void calibrate_tsc(void)
+/* the 8254 channel 0 is the time base (486: no time stamp counter) */
+static void time_init(void)
 {
-    u32 t0, t1, c0, c1;
-    t0 = vmm_system_time();
-    while ((t1 = vmm_system_time()) == t0) ;
-    c0 = cpu_rdtsc_lo();
-    while (vmm_system_time() - t1 < 50) ;
-    c1 = cpu_rdtsc_lo();
-    tsc_per_us = (c1 - c0) / 50000UL;
-    if (!tsc_per_us) tsc_per_us = 1;
+    int i;
+    u8 odd = 0;
+    if (time_ready) return;
+    /* BIOS channel 0 is mode 3 (square wave): the latched count moves by 2 per
+       1.193 MHz clock and its low bit is 0. Windows' VTD reprograms it to mode 2
+       (a 20 ms tick), where it moves by 1. */
+    for (i = 0; i < 16; i++) odd |= (u8)(pit0() & 1);
+    pit_shift = odd ? 0 : 1;
+    pit_acc = 0;
+    pit_last = pit0();
     ms_base = vmm_system_time();
-    tsc_base = cpu_rdtsc64();
-    tsc_per_ms = (c1 - c0) / 50UL;
-    if (!tsc_per_ms) tsc_per_ms = 1;
+    time_ready = 1;
 }
 
 static int find_cb(struct crs *c)
@@ -1522,15 +1556,7 @@ static void core_start(u32 vm, struct crs *c, int pnp)
     }
     if (cb->magic != WIN_MAGIC) return;
     if (cb->opts & OPT_COM1) com_port = 0x3F8;
-    if (cb->tsc_khz) {
-        tsc_per_ms = cb->tsc_khz;
-        tsc_per_us = tsc_per_ms / 1000;
-        if (!tsc_per_us) tsc_per_us = 1;
-        ms_base = vmm_system_time();
-        tsc_base = cpu_rdtsc64();
-    } else {
-        calibrate_tsc();
-    }
+    time_init();
     /* 2 MB (WINUSB: 4 MB for camera frames) physically contiguous, fixed, below 4 GB, 64K aligned */
 #ifdef WIN_USB
     for (pages = 1024; pages >= 128; pages /= 2) {
@@ -1586,7 +1612,7 @@ void vxd_core_start_pnp(void)
     u32 vm = vmm_sys_vm();
     if (!core_up) core_start(vm, NULL, 1);
     if (!core_up) return;
-    if (!tsc_per_us || !cb->tsc_khz) calibrate_tsc();
+    time_init();
     started = 1;
     vmm_set_timeout(timer_ms, (void *)thk_timer, 0);
 }
@@ -1600,7 +1626,7 @@ static int device_init(u32 vm, struct crs *c)
     if (vmm_version() < 0x400) sysvm = vm;
 #endif
     if (!core_up) return 0;
-    if (!tsc_per_us || !cb->tsc_khz) calibrate_tsc();
+    time_init();
     started = 1;
     if (!standalone) {
         cb->vxd_entry = vmm_alloc_v86_cb((void *)thk_v86api, 0);
@@ -1640,8 +1666,8 @@ static u8 sb_line;
 
 u32 plat_us(void)
 {
-    if (!tsc_per_us) return vmm_system_time() * 1000UL;
-    return (u32)((cpu_rdtsc64() - tsc_base) / tsc_per_us);
+    if (!time_ready) return vmm_system_time() * 1000UL;
+    return (u32)(pit_ticks() * 1000000ULL / PIT_HZ);
 }
 
 u8 *plat_sb_mem(u32 lin, u32 len)
diff --git a/src/vxd/vxdent.asm b/src/vxd/vxdent.asm
index 2255fa1..1c5458e 100644
--- a/src/vxd/vxdent.asm
+++ b/src/vxd/vxdent.asm
@@ -435,12 +435,6 @@ _vmm_profile_bool:
         pop esi
         ret
 
-; u64 cpu_rdtsc64(void)
-global _cpu_rdtsc64
-_cpu_rdtsc64:
-        rdtsc
-        ret
-
 ; ---------------------------------------------------------------------------
 ; service wrappers (cdecl, preserve ebx esi edi ebp)
 
@@ -1368,9 +1362,3 @@ _vpicd_request:
         pop ebx
         ret
 %endif
-
-; u64-free cpu helpers
-global _cpu_rdtsc_lo
-_cpu_rdtsc_lo:
-        rdtsc
-        ret
