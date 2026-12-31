# Idle power investigation

Updated on 31 December 2026. The latest USB-free pair uses the exact
WLAN I/A RAM image, signed Wi-Fi 12, camera 25, runtime 53, power 5,
and RTC 4. WLAN L1 on uses 0.486 W. L1 off uses 0.772 W. Both
ten-minute tests pass. All five unused domains restore context and return
to off. See the WLAN L1 power pair below. The older measurements keep
their original package versions.

## Signed WLAN startup and firmware counters, 31 December 2026

Signed kernel 22 is flashed to boot_a. Runtime 54 selects WLAN-only L1
after normal boot. The driver reports L1.2. Modem L1 remains off, with
zero L1 sequence counts. The installed kernel and slot checks pass.
Phosh, Wi-Fi, modem registration, protection services, and all five
domain startup checks pass. No system service fails. The original
packaged kernel guard is restored. No userdata or vendor image is flashed.
The WLAN power measurement above uses the earlier matched RAM pair.
It is not a new power measurement of the signed image.

The signed thirty-second RTC test lasts 29.903 seconds. Timekeeping is
suspended for 28.261 seconds. The same-boot alarm wake passes, the alarm
clears, and Wi-Fi returns. All five domain contexts restore and return
to off. WLAN L1 stays enabled and modem L1 stays disabled. Protection
and service checks pass again. USB stays connected for this functional test.

A separate private ACPM RAM diagnostic confirms the public firmware
buffer formats. It uses the existing SRAM owner and adds no register
write, mailbox command, IPC payload read, or background task. All three
root-only files pass device reads. The diagnostic is absent after normal
boot. It is not included in the signed kernel RPM.

The two-minute RTC cycle lasts 120.221 seconds. Timekeeping is suspended
for 118.481 seconds. The same-boot alarm wake passes, the alarm clears,
and Wi-Fi returns. All five domains restore their complete context and
return to off. USB stays connected. This test does not measure battery power.

At 49,152,000 firmware ticks per second, each core records about 119
seconds of completed power-down time. Cluster counters do not advance.
All SoC, MIF, and SLC sleep records remain zero. The AoC MIF request has
one assertion and no recorded release at both boundaries. The GSA request
has a recorded release. FlexPMU AP and MIF sleep counters remain zero.
These results identify cluster preparation and the AoC memory request
as the next source checks. They do not assign a watt value to either.

The active AoC firmware node explicitly sets force-vnom to zero. A
missing-property concern in the imported driver does not explain this
phone's current power. The meaning and stock default of the separate
VoLTE MIF-release parameter still require source review. No AoC reload,
modem reset, or memory-vote write is used.

The earlier thirty-second diagnostic woke early after a CP-to-AP GPIO
wake. Its RTC pass check fails correctly. The later two-minute test
reaches RTC wake normally. Preserve both records. Keep freeze and all
protection services active during the next cluster and memory-vote tests.

## Signed TNR startup, 31 December 2026

Signed power 5 and runtime 53 pass normal boot with kernel 21 and Wi-Fi
11. GDC, MCSC, BO, G3AA, and TNR are off through one protected startup
service. The installed kernel and slot checks pass. Phosh, modem
registration, Wi-Fi, cameras, audio, and protection services pass. No
system service fails. Both RPM signatures pass on the device.

TNR uses all 53 public saved registers. It retains both conditional QCH
writes and reads their condition through the existing OTP regmap. The
current phone correctly takes the non-matching branch. No OTP write or
second register mapping is added. Missing devices, regmaps, read failures,
and failed write checks reject the request. The shared callback restores
power and the full saved context after a failed pre-off step.

Five providers pass 55 callback and error-path cases. Separate tests use
the actual TNR condition functions and cover partial-write restoration.
Runtime passes 22 startup and restoration cases. TNR passes six controlled
device cycles and front/main capture while off. Its local thirty-second
RTC test restores all context and returns TNR to off.

The signed thirty-second RTC cycle lasts 29.991 seconds. Timekeeping is
suspended for 28.264 seconds. Every domain restores context and returns
to off. The alarm is cleared and Wi-Fi returns. USB stays disconnected.
The signed five-domain checkpoint passes two ten-minute USB-free tests.

| Wi-Fi | Average current | Average power | Cycle time | Timekeeping suspended |
| --- | --- | --- | --- | --- |
| On | 216.0 mA | 0.864 W | 600.006 seconds | 598.502 seconds |
| Off | 155.9 mA | 0.624 W | 600.227 seconds | 598.894 seconds |

Both logind sleep notices and same-boot RTC wake pass. Every domain
restores its complete context and returns to off. The alarm clears and
Wi-Fi returns. No checked kernel, Wi-Fi, UFS, or PHY fault occurs.
Timer IRQ rates are 1.58 and 1.97 per second. Every CPU
records accepted sleep entries. Protection stays active. The modem stays
registered. No cellular data, SMS, or call test is run.
Both native cameras then capture three buffers. Sensor supplies return
to idle. All five domains stay off. No photo file is saved.

The Wi-Fi radio and PCIe-link difference is
60.1 mA / 0.240 W. The remaining
0.624 W floor is still high. These are single gauge samples.
A one-milliampere-hour counter step changes a ten-minute estimate by
about 6 mA. Temperature and charge differ from the earlier three-domain
pair. Do not assign the version difference to one driver. Repeat matched
thirty-minute tests before the final power budget.

Power 5 and runtime 53 signed builds are
[11632192](https://copr.fedorainfracloud.org/coprs/build/11632192) and
[11632193](https://copr.fedorainfracloud.org/coprs/build/11632193).
COPR source commit is `e68b855`. New userdata images require runtime 53.
The standard rootless `make build` passes. The 3 GiB filesystem, package
versions, startup presets, matching kernel, and image ownership pass.
A repeated build skips all three images. No userdata or vendor image
is flashed during these tests.

## Next platform power checks

The private WLAN I/A kernel passes its build, all 9423 core symbol CRCs,
and a complete DT comparison. Only four WLAN properties change. Its RAM
boot image uses this builder's ramdisk and passes header, AVB, and LZ4
checks. The exact-image guard passes local rejection tests. The candidate
runs from RAM. Its temporary guard also accepts the original signed
kernel for recovery. No boot, userdata, or vendor partition is flashed.

With L1 disabled, thirty-second RTC tests pass with Wi-Fi on and off.
Both alarms clear and Wi-Fi returns. All five domains restore context
and return to off. No checked kernel, Wi-Fi, UFS, or PHY fault occurs.
USB stays connected. These tests do not measure battery power.

Both PCIe channels have I/A resources. A global L1 switch could also
change the modem channel at its next normal link start. Wi-Fi 12 adds
a read-only selector that restricts experimental L1 to WLAN by default.
All five source tests and the full module build pass. All 21 exported
PCIe symbol CRCs match Wi-Fi 11. Signed COPR build
[11633167](https://copr.fedorainfracloud.org/coprs/build/11633167) passes.
Its signature, installation, loaded module notes, and RAM startup checks
pass on the phone. The WLAN-only test enables L1 and reconnects Wi-Fi.
The driver reports L1.1 before sleep and L1.2 after thirty-second RTC wake.
The modem L1 policy stays disabled and its L1 sequence counts stay zero.
RTC tests pass with Wi-Fi on and off. Both alarms clear and Wi-Fi returns.
All five domain contexts and hardware fault checks pass. Both native
cameras then capture three buffers. Sensor supplies return to idle.
These USB-connected tests confirm function. The later USB-free pair
measures the power saving. Normal signed boot and automatic L1 startup
remain unqualified.

A separate source check finds the PDP VRA gate mapped to the PDP BUS
register. The public VRA register is 0x20f4. A private one-line fix passes
source checks. It is excluded from the WLAN image. PDP/IPP and DNS/ITP
need explicit parent control before further unused-domain tests.

Google exposes CORE_STATS and SOC_STATS through named ACPM buffers.
The public formats cover CPU, cluster, MIF, and full-system residency.
Linux currently has no named-buffer view. Add a bounded read-only view
inside the existing ACPM owner before further cluster changes. The private
diagnostic passes 39 metadata and snapshot tests, 50,000 bounds tests,
and a kernel compile check. FlexPMU reads use only four public counters.
They skip IPC and log fields. The diagnostic adds no register write,
mailbox command, or background task. It is not installed or published.
Its separate full kernel build passes. The DT matches signed kernel 21,
and all 9423 core symbol CRCs match. Its boot image uses this builder's
ramdisk and passes header, AVB, kernel, and compression checks. The tested
parameter name is `acpm_protocol.residency_stats=1`. A separate RAM test
must confirm the firmware format. No cluster saving is claimed.

COPR commit `9ad3794` packages the device-tested WLAN DT change as kernel
22. Fresh RPM preparation and all existing kernel source checks pass.
Signed build [11633239](https://copr.fedorainfracloud.org/coprs/build/11633239)
passes. Both kernel RPM signatures pass. Its DT matches the RAM candidate,
and all 9423 core symbol CRCs match. It contains no ACPM diagnostic.
The builder now requires kernel 22. Its separate rootless boot build and
image checks pass. Normal signed boot remains pending. L1 stays off by
default until its tested startup setting is installed.

Raw records remain in the ignored build tree. Private plans are in /tmp.
The modem, protection, UFS settings, and freeze default remain unchanged.

## Signed G3AA startup, 31 December 2026

Signed power 4 and runtime 52 pass normal boot with kernel 21 and Wi-Fi
11. GDC, MCSC, BO, and G3AA are off through one protected startup service.
The installed kernel and slot checks pass. Phosh, modem registration,
Wi-Fi, cameras, audio, and protection services pass. No system service
fails. The temporary G3AA prototype is gone after reboot.

| Wi-Fi | Requested time | Cycle time | Timekeeping suspended |
| --- | --- | --- | --- |
| On | 30 seconds | 29.616 seconds | 27.979 seconds |
| Off | 120 seconds | 120.083 seconds | 118.781 seconds |

Each RTC test restores all four contexts and returns every domain to off.
The alarm is cleared and Wi-Fi returns. USB is disconnected. These short
functional tests do not give a useful battery-power estimate.

Power 4 and runtime 52 signed builds are
[11631652](https://copr.fedorainfracloud.org/coprs/build/11631652) and
[11631654](https://copr.fedorainfracloud.org/coprs/build/11631654).
Both RPM signatures pass on the device. COPR source commit is `92eca43`.
The builder requires runtime 52 for new userdata images. The standard
rootless `make build` passes. The 3 GiB filesystem, startup presets, and
package versions pass. Its kernel matches boot.img. All images belong to
the invoking user. A repeated build skips all three files. No userdata or
vendor image is flashed.

## Current results

| Item | Result | Open work |
| --- | --- | --- |
| Wi-Fi-off resume | Signed Wi-Fi 11 passes normal boot and RTC wake with Wi-Fi on and off. | Test connected PCIe low-power states. |
| Wi-Fi-on sleep entry | Scan preparation and bounded wake-lock expiry pass. Signed startup and a ten-minute RTC repeat pass. | Repeat matched USB-free power tests. |
| Sleep power | The kernel 21 pair gives 168.1 mA / 0.684 W with Wi-Fi off and 227.8 mA / 0.929 W with Wi-Fi on. | Reduce the remaining hardware power floor. Repeat longer matched tests. |
| CPU deep idle | Signed kernel 21 prepares each CPU for freeze. All eight CPUs record accepted sleep entries. Normal boot and RTC repeats pass. | Measure savings and qualify the separate last-core cluster sequence. |
| Unused GDC | Signed power 3 and runtime 51 keep GDC off after protected startup. Both cameras and RTC repeats pass. | Combined USB-free pair passes. Isolate further savings. |
| Unused MCSC | Six controlled cycles, both native cameras, signed startup, and RTC repeats pass. All 50 saved registers restore. | Combined USB-free pair passes. Isolate further savings. |
| Unused BO | Six controlled cycles, both native cameras, signed startup, and RTC repeats pass. All 17 saved registers restore. | Combined USB-free pair passes. Isolate further savings. |
| Unused G3AA | Signed power 4 and runtime 52 pass normal boot and RTC wake with Wi-Fi on and off. All 21 saved registers restore. | Measure the combined USB-free power. |
| WLAN I/A | The public resource and three clocks are checked. The complete candidate Bluejay DT compiles. | RAM-boot the candidate and qualify L1 substates. No live PCIe setting is changed. |

## USB-free power pair, 31 December 2026

Signed kernel 21, Wi-Fi 11, power 3, and runtime 51 pass two ten-minute
USB-free RTC tests. GDC, MCSC, and BO stay off. G3AA is not loaded during
this pair.

| Wi-Fi | Average current | Average power | Cycle time | Timekeeping suspended |
| --- | --- | --- | --- | --- |
| On | 227.8 mA | 0.929 W | 600.456 seconds | 599.058 seconds |
| Off | 168.1 mA | 0.684 W | 599.523 seconds | 598.222 seconds |

Both logind sleep notices pass. The RTC wakes the same boot and its alarm
is cleared. All three domains restore context and return to off. Every
CPU records two or three accepted sleep entries. Timer IRQ rates are
1.68 and 1.78 per second. No checked kernel, Wi-Fi, UFS, or PHY fault
occurs. Wi-Fi returns. Protection services remain active. The modem stays
registered, with no active call or connected data bearer.

The difference is 59.7 mA and 0.245 W. It estimates the combined Wi-Fi
radio and PCIe-link share under these conditions. About 74 percent of the
Wi-Fi-on power remains with Wi-Fi off. The remaining 0.684 W floor is
still high. This test uses freeze, not full suspend-to-RAM.

These are single gauge samples. Charge-counter losses are 38000 and
28000 microampere-hours. Temperature falls from 27.7 C to 26.2 C in the
on arm, and from 26.5 C to 25.2 C in the off arm. Start temperature and
charge differ from the older kernel 20 pair. Do not assign the difference
between versions to one driver. A one-milliampere-hour counter change
affects a ten-minute estimate by about 6 mA. Repeat matched thirty-minute
tests for the final power budget. Raw records stay in the ignored
`build/night/power-usbfree51/` directory.

G3AA then passes six controlled power cycles. Both native cameras capture
three buffers while it is off. Thirty-second RTC wake restores all 21
saved registers and returns it to off. The test restores its held-on
state at completion. Power 4 and runtime 52 add the tested source.
Signed installation and normal boot remain the next checks.

## Earlier functional repeats

The current ten-minute repeat lasts 599.519 seconds. Timekeeping is
suspended for 598.155 seconds. Every CPU records two accepted sleep
entries. The timer IRQ change is 996, or 1.66 per second over the cycle.
No checked kernel, Wi-Fi, UFS, or PHY fault occurs. All three domains
restore context and return to off. Both native cameras capture after wake.

The functional repeats in this section keep USB connected. They do
not measure sleep power. The older USB-free pair below keeps its original
package versions.

The first USB-free ten-minute Wi-Fi-off test with signed Wi-Fi 10 passes.
It measures 192.0 mA and 0.778 W over 599.90 seconds. Timekeeping is
suspended for 598.51 seconds. The charge counter falls by 32000
microampere-hours. Temperature falls from 31.6 C to 29.8 C. The timer IRQ
rate is 1.60 per second. Accepted PSCI entries remain zero. There are no
checked kernel errors or failed services. The modem stays registered.
Wi-Fi reconnects after RTC wake. The scan candidate is not loaded.

The matched Wi-Fi-on arm also passes. It measures 276.0 mA and 1.108 W
over 599.96 seconds. Timekeeping is suspended for 598.59 seconds. The
charge counter falls by 46000 microampere-hours. Temperature falls from
30.1 C to 29.8 C. The timer IRQ rate is 1.77 per second. RTC wake, Wi-Fi
restoration, and service checks pass. No checked kernel fault occurs.

The difference is 84.0 mA and 0.330 W. This estimates the combined Wi-Fi
radio and PCIe-link share under these test conditions. It includes any
other state change caused by disabling Wi-Fi. It does not isolate radio
power from PCIe power. About 70 percent of the measured Wi-Fi-on power
remains with Wi-Fi off. The remaining 0.778 W floor is still high.

These are single ten-minute samples with the same signed kernel and
driver. The start temperatures and voltages differ. A one-milliampere-hour
charge-counter change affects a ten-minute estimate by about 6 mA.
Repeat matched thirty-minute tests before treating the difference as an
exact power budget. Raw results are in the ignored
`build/night/power-diagnostic/power600/` directory.

COPR test build
[11623401](https://copr.fedorainfracloud.org/coprs/build/11623401) passes.
The signed Wi-Fi 10 runtime RPM is installed from the custom test
repository. The normal kernel image check and Wi-Fi RPM verification pass
through reboot. Protection services, modem startup, and Wi-Fi pass.
Temporary phase controls and the USB kernel log reader are removed.
The source change is committed and pushed to the main COPR repository.

## Earlier USB-free baseline

The ten-minute test enters suspend-to-idle through logind. The RTC wakes
the same boot after 599.626 seconds. Timekeeping is suspended for 597.954
seconds. Both logind sleep notices pass. No early system wake is recorded.

The charge counter falls by 44000 microampere-hours. This gives a coarse
average of 264.2 mA and 1.064 W. The estimate includes preparation and
resume. Battery temperature falls from 31.3 C to 28.6 C. Use matched tests
before assigning a power change to one driver.

The systemd setting is `SuspendState=freeze`. This selects suspend-to-idle.
The kernel also advertises `mem`. This baseline does not test full
suspend-to-RAM. Timekeeping suspension does not prove core, cluster, or
whole-SoC power-down.

The cycle adds 1637 ARM timer IRQs, or 2.73 per second. Accepted PSCI sleep
entries stay at zero. The earlier entry and timer storm is absent. The
RTC alarm event and IRQ each increase once. No checked UFS, Wi-Fi, modem,
or camera fault occurs. Continuous userspace work does not explain the
whole sleep interval.

Evidence is in the ignored `build/night/sleep600-20261230/` directory.
Keep raw device logs out of Git.

## Wi-Fi-off resume fix

The previous driver hangs when Wi-Fi is off before system sleep. A
checked diagnostic RAM kernel and an authenticated USB kernel log reader
identify endpoint `0000:01:00.0` callback `pci_pm_resume`. It starts and
does not return. Other resume tasks wait for that device. The last driver
message is `dhdpcie_resume_dev: Enter`.

The GS101 resume helper assumes that the PCIe link stayed on during
suspend-to-idle. The normal endpoint resume path can then access a link
that was already off. The new driver records this state at suspend. It
leaves the link off at resume. Normal Wi-Fi setup enables it after wake.
The fix changes no interrupt mask or hardware power sequence.

The local module builds for the exact kernel 20 ABI. Tests of the actual
suspend and resume callbacks pass for GS101 and other platforms. They
cover online and offline links, freeze and mem, reset state, and
per-cycle cleanup. All six device, late, and no-IRQ phase tests pass with
Wi-Fi on and off. Each test records its exact phase marker and restores
its control and Wi-Fi state.

The full diagnostic RTC test passes in 30.09 seconds. Timekeeping is
suspended for 28.48 seconds. The installed-kernel RTC test passes in
29.59 seconds, with 28.03 seconds of timekeeping suspension. Each alarm
fires and is cleared. Wi-Fi reconnects. There are no failed services or
checked kernel faults. USB is connected during these tests, so they do
not measure battery power.

Evidence is in `build/night/power-diagnostic/wifi10-local-summary.json`
and `build/night/power-diagnostic/candidate-r3/`. Raw logs remain private.

The first diagnostic phase attempt was invalid. Its helper wrote a
newline to a kernel string parameter. The kernel kept the newline, so
the phase comparison did not match. The attempt allowed full sleep
without an RTC alarm. Power returned the desktop. Later tests write and
verify exact parameter values without a newline. The invalid attempt
provides no phase result.

## Wi-Fi scan preparation

Two later Wi-Fi-on RTC tests reject sleep before CPU idle. The first
reports only an active scan wake lock. The second waits 65 seconds without
SSH traffic before sleep. Both alarms are cleared, and the desktop
returns. These attempts do not measure battery power.

A separate local candidate completes pending scans in the PM notifier,
before Linux freezes tasks. It uses the existing scan-cancel function.
That function sends the firmware abort, reports scan completion, and
releases the scan wake lock. The scan admission check rejects new GS101
scans while the system-sleep flag is set. The module builds, and tests of
the actual PM and scan admission functions pass.

The first active-scan device test clears the scan wake lock. It still
rejects sleep because receive and control wake locks remain active after
firmware commands. The alarm is cleared, and Wi-Fi returns. This is an
invalid power test. A revised candidate waits before task freeze for
normal wake-lock expiry, with a two-second limit. It forces no unlock.
Tests cover transient and persistent locks and confirm the bound. The revised active-scan test passes in 30.03 seconds, with 28.54 seconds
of timekeeping suspension. RTC cleanup, Wi-Fi, and service checks pass.
COPR build 11623465 passes. The signed Wi-Fi 11 runtime RPM is installed
and verifies on the device. Normal boot validation is pending. The source
change is committed and pushed to the main COPR repository.

## Retained hardware candidates

| Candidate | Evidence | Next check |
| --- | --- | --- |
| CPU and clusters | PSCI sleep entries fail. WFI fallback is active. | Qualify Google CPU preparation and firmware hints. |
| Unused power domains | DPU, DISP, G3D, embedded G3D, HSI0, HSI2, PDP, DNS, G3AA, IPP, ITP, MCSC, GDC, TNR, BO, and TPU are on at sleep boundaries. CSI and MFC are off. | Test one complete unused leaf domain. |
| Wi-Fi PCIe | The retained D0 link has no L1 substate. I/A support is missing from its device tree. | Check both endpoint capabilities and the owned controller sequence. |
| Clocks and regulators | The running command line repeats `clk_ignore_unused` and `regulator_ignore_unused`. | Check active consumer references before removing either flag. |
| Display and GPU | Display startup uses `pd_keep=1`. Late callbacks gate display clocks. GPU power-domain control remains incomplete. | Measure physical domain state and audit runtime power control. |
| USB | Cable-free runtime state can remain active. | Check physical HSI0 state during USB-free sleep. |

## Cluster source check

Google revision `204078758737776959ecc85c527a00fd2cabb62f` separates
Linux CPU preparation from ACPM firmware tables. The Linux branch defines
three cluster status registers. Each cluster has zero on and off rows.
`pmucal_cpu_cluster_disable()` writes the CPD firmware hint. Cluster enable
clears the hint. Neither calls a register table when its row count is zero.
Do not add a direct cluster PMU power write or copy the ACPM branch.

The caller checks all online sibling states, next-timer residency, allowed
CPU masks, and other last-core hints under a shared lock. The first exit
marks the mode busy and clears its hint before CPU restoration. A candidate
must keep these selection and cleanup rules. Keep full-system SICD and
wake-mask writes separate. Qualify a RAM image before persistent use.

Signed kernel 21 already prepares individual CPUs for freeze. All eight
CPUs record accepted entries in RTC tests. This proves accepted CPU sleep
entry. It does not prove cluster residency or a measured power reduction.
| Modem | Registration stays enabled. The baseline has no checked transport fault. | Read retained link state without cellular traffic. |

The power-domain evidence comes from a read-only PMU module. It records
samples at CPU PM callback boundaries during a successful 19.611-second
RTC cycle. The largest gaps are consistent with WFI fallback. All CPU
status bits and cluster status bits are on at these boundaries. These
samples do not prove continuous hardware residence or watts per domain.
USB is connected in this diagnostic cycle.

The ACPM clock provider has rate operations but no enable or status
operations. Its `hardware enable=Y` clock-summary field does not prove
physical gating state. Use PMU status and the actual CMU gate registers
through their owned drivers. Do not assign power from a virtual clock row.

After the Wi-Fi-off RTC cycle, 71 actual `gout_*` gate rows have zero
enable, prepare, and protection counts, with hardware enable `Y`. The
GS101 clock source defines these gates without a critical flag. Fifteen
have an individual ignore-unused flag. The global boot flag prevents
normal unused-clock cleanup for the other gates too. This
sample is taken after resume. It does not prove their state during sleep.

The rows include eight camera input clocks, BO and TPU clocks, and USB,
UFS, PCIe, display, and system bus clocks. The native camera sensors use
input clocks 0, 1, and 3. Check consumer ownership and the complete parent
tree before cleanup. A zero enable count does not prove that hardware
does not need a bus or PHY clock.

The clock flags come from vendor boot, the kernel device-tree handoff,
and stock chosen properties. Changing only `boot/boot.cmdline` cannot
remove them all. Remove flags only after display, USB, camera, GPU, UFS,
and fabric consumers have correct clock and regulator references.

## Google source checks

The local source includes the Google CPU, local-domain, system, and
power-mode code at revision
`204078758737776959ecc85c527a00fd2cabb62f`.

Google uses C2 hint 1, cluster power-down hint 2, and SICD hint 3. Per-core
hint offsets are PMU `0x0860` through `0x087c`, with a stride of 4. Writes
use `set_priv_reg()`. The imported Samsung header defines
`SMC_CMD_PRIV_REG` as `0x82000504`. A direct MMIO write is not equivalent.
The complete CPU sequence also uses the BID interrupt-controller block.
Linux already has this core preparation code in `exynos-pmu.c`. The live
device tree has the required `google,pmu-intr-gen-syscon` property.

Google's `suspend_noirq` callback sets `system_suspended` without a state
check. Linux calls this phase for freeze too. Thus this source does not
prove that Google's normal CPU idle preparation runs in our
suspend-to-idle path. Check the CPU and system paths before copying them.

Linux has the same state-selection problem. Its no-IRQ callback sets
`sys_insuspend=true`. The CPU PM entry callback then skips C2 preparation
in freeze. A new read-only thirty-second RTC test passes. All eight
largest-gap start samples show zero hints and CPU status bits of one.
Some hints become one after resume during normal CPU idle. This supports
the missing preparation in freeze. Boundary samples do not prove full
hardware residence.

The checked RAM candidate changes this condition behind the test option
`exynos_pmu.gs101_s2idle_prepare=1`. It uses the existing preparation code
for freeze and leaves mem behavior unchanged. The option is off by
default. The kernel builds with exactly the same exported symbol table
as kernel 20. Tests of the actual no-IRQ callbacks pass for default,
freeze, mem, and resume. The boot image passes header and AVB checks and
uses the builder ramdisk. RAM boot passes with the expected GNU build ID
and the preparation option enabled. USB SSH, protection services, camera
startup, and signed Wi-Fi 11 startup pass. The first RTC attempt stops in
preflight because the helper compares a sysfs value with its display
newline. No alarm is set and no sleep occurs. The corrected preflight
passes. The corrected thirty-second RTC test passes in 30.283 seconds.
Timekeeping is suspended for 28.153 seconds. The RTC event and IRQ each
increase once. The alarm is cleared, and no system service fails.

Each CPU records two accepted sleep entries. The earlier signed-kernel
power pair records zero. The largest CPU PM gaps are 27.2 to 28.2 seconds.
All gap starts are CPU PM entry events with C2 hint 1. Six or seven other
CPU status bits are off at each start. The previous test has exit events
with zero hints and all CPU status bits on. These boundary samples
support the preparation fix. They do not measure continuous cluster
residence or power per CPU. Cluster status bits still indicate on.

Rejected entries also remain. Their deltas include normal idle before
and after sleep. The reported accepted sleep time is only about one
millisecond per CPU. This counter uses a local clock that stops during
timekeeping suspension. Use the hardware counter gaps and whole-cycle
`CLOCK_BOOTTIME` for elapsed time. The cycle adds 2353 ARM timer IRQs,
including preparation and resume. USB is connected and charging, so
this test provides no battery power result.

The two-minute repeat also passes. The cycle lasts 119.598 seconds, with
117.791 seconds of timekeeping suspension. Each CPU again records two
accepted sleep entries. The largest CPU PM gaps are 116.9 to 117.8
seconds. All gap starts have C2 hint 1. The cycle adds 1554 ARM timer
IRQs. No checked Wi-Fi trap, UFS/PHY fault, kernel fault, or failed
service occurs. The RTC alarm is cleared. The modem is registered at
preflight. USB remains connected during this functional test.

The read-only PMU test module is removed after these checks. The next
test measures ten minutes of USB-free sleep with Wi-Fi on and the CPU
preparation option enabled. The CPU source fix is still a RAM candidate.
It is not installed in the persistent kernel. These tests keep the
installed userdata and vendor boot images.

Local domains require clock save and restore, the complete off and on
sequences, parent links, and secure-state calls where required. GDC has
79 save-table entries: 43 save/restore entries and 36 diagnostic reads.
TNR has 101 entries and additional conditional off steps. A configuration
bit write alone is incomplete. Use a proper `genpd` provider, bounded
status checks, active consumer links, and safe error recovery.

## Diagnostic commands

Run these commands as root. They read the current state.

```sh
cat /sys/power/state
cat /sys/power/mem_sleep
systemd-analyze cat-config systemd/sleep.conf
cat /proc/cmdline
cat /sys/kernel/debug/wakeup_sources
cat /proc/interrupts
cat /proc/stat
ps -eo pid,comm,stat,pcpu --sort=-pcpu | head -25
cat /sys/kernel/debug/pm_genpd/pm_genpd_summary
cat /sys/kernel/debug/clk/clk_summary
cat /sys/kernel/debug/regulator/regulator_summary
cat /sys/kernel/debug/pcie-gs101/status
cat /sys/kernel/debug/pcie-gs101/l1ss
cat /sys/kernel/debug/pcie-gs101-modem/status
systemctl --failed --no-pager
```

Read CPU counters before and after one sleep cycle:

```sh
for state in /sys/devices/system/cpu/cpu[0-9]*/cpuidle/state*; do
    printf '%s\n' "$state"
    for name in name usage time rejected s2idle/usage s2idle/time; do
        if test -f "$state/$name"; then
            printf '%s=' "$name"
            cat "$state/$name"
        fi
    done
done
```

Use a checked RTC alarm for power tests. Disconnect USB and stop media.
Keep the modem registered and all protection active. Record charge,
voltage, temperature, and `CLOCK_BOOTTIME` before and after sleep. Send no
SSH traffic during the interval. Verify both sleep notices, the same
boot, RTC IRQ and event changes, and no early wake. Clear the alarm after
resume. Allow the extra 60-second recovery wait before a manual restart.

## CPU source checks before further power changes

The public Google CPU device tree at tag `android-16.0.0_r0.9` sets
10000 microseconds as the target residency for all cluster modes.
The allowed masks are CPUs 4-5 and 6-7. The little-cluster mode has no
entry-allowed property. The Google parser treats that absence as a
disabled mode. Keep those masks in a future candidate. Do not enable
all clusters by default. Full-system SICD remains a separate experiment.

Kernel 21 handles CPU_PM_ENTER and CPU_PM_EXIT in its GS101 notifier.
It does not handle CPU_PM_ENTER_FAILED. The kernel notifier core sends
that failure notice to successful earlier notifiers if a later notifier
rejects entry. A source-only test confirms that the current callback
omits cleanup for 100 repeated failures. A candidate calls the existing
online cleanup for that notice. Its 100 cycles, normal exit, reboot
exclusion, and lock checks pass.

This control-flow finding does not prove that a later notifier failed
in the measured sleep tests. The signed checkpoint records accepted
CPU sleep entries and no entry storm. The cleanup candidate is not
installed or published. Qualify it with rejected-entry diagnostics and
a RAM test before persistent use. It adds no register sequence.

## Further local-domain source review

The public Google GS101 PMUCAL revision is
`204078758737776959ecc85c527a00fd2cabb62f`. The parent links and secure-state
addresses come from Google device-tree tag `android-16.0.0_r0.9`.
Counts below exclude diagnostic read entries.

| Domain | Saved registers | Google parent | Further requirements |
| --- | --- | --- | --- |
| G3AA | 21 | None | The local complete-table candidate passes eleven callback cases and builds for kernel 21. Audit native consumers before device tests. |
| TNR | 53 | None | Keep both conditional QCH writes and their CHIPID check. |
| TPU | 36 | None | Keep conditional context selection and the PLL wait. |
| IPP | 54 | PDP | Add the parent link before qualification. |
| DNS | 34 | ITP | Add the parent link before qualification. |
| ITP | 17 | None | Audit its DNS child and camera consumers. |
| PDP | 40 | None | Audit its IPP child and camera consumers. |

A short save table does not prove that a domain is safe to turn off.
Each provider must claim its clocks and register regions. It must keep
complete context, secure-state operations, parent links, and bounded
status checks. It must reject an active native consumer. Qualify one
domain at a time with both cameras and RTC wake. Keep display, GPU,
storage, modem, USB, AOC, and shared fabric domains under their active
drivers. No new domain in this table is changed on the phone.

## Fix order

1. Keep the signed CPU, Wi-Fi, GDC, MCSC, and BO fixes. Normal startup,
   RTC repeats, and fresh image checks pass.
2. Measure the combined changes in a matched USB-free power test.
3. Qualify WLAN I/A resources and PCIe low-power states in a RAM image.
4. Qualify last-core cluster selection and firmware hints separately.
5. Audit clock consumers and further unused leaf domains. Remove
   ignore-unused flags one at a time after those checks.
6. Repeat each matched thirty-minute USB-free setting twice. Keep
   temperature, voltage, modem registration, and protection comparable.

Full suspend-to-RAM is a separate later experiment. Keep
`SuspendState=freeze` until full system sleep passes Power and RTC wake,
UFS, modem PCIe, Wi-Fi, and display resume checks. Do not use a new
system-sleep mode as an untested power workaround.

## Signed source checkpoint, 31 December 2026

COPR commit `fb8d80a` contains the tested CPU preparation and Wi-Fi fixes.
Commit `06ecb86` makes runtime 48 require kernel 21 and Wi-Fi 11. Both
commits are pushed. The three main-repository builds pass:

| Package | Release | COPR build |
| --- | --- | --- |
| Kernel | `7.3.0-21` | [11624047](https://copr.fedorainfracloud.org/coprs/build/11624047) |
| Wi-Fi | `7.3.0-11` | [11624046](https://copr.fedorainfracloud.org/coprs/build/11624046) |
| Runtime | `1.0-48` | [11624041](https://copr.fedorainfracloud.org/coprs/build/11624041) |

Kernel 21 has the same 10975 exported symbol entries as kernel 20.
The final CPU change uses the existing GS101 preparation for
`PM_SUSPEND_TO_IDLE`. It keeps the full system-sleep and reboot paths.
It has no diagnostic option or new register sequence. The build runs
tests of the actual callbacks for freeze, mem, reboot, and hotplug.

The builder now requires kernel 21 for boot and userdata. Future userdata
images require runtime 48. The signed packages are installed. Normal boot passes with the strict
installed-image check. Slot a is confirmed. Phosh, Wi-Fi, modem
registration, camera setup, audio setup, and protection services pass.
No system service fails. The original runtime kernel guard is restored.
The first normal-boot RTC test passes in 30.038 seconds. Timekeeping
is suspended for 28.319 seconds. Each CPU records two accepted sleep
entries. The alarm is cleared, and Wi-Fi returns. USB is connected, so
this test does not measure power. Longer repeats are in progress. The CPU power saving has not been measured.

## Checked GDC power control

The new `pixel6a-power` RPM provides a genpd driver for the unused GDC
domain. It uses the complete public Google save, secure-state, power,
and restore sequence. It claims the three TOP clocks and both register
regions. Each status wait has a 20 ms limit. It rejects an existing
native GDC consumer. The module starts with an active reference and
performs no power-off before the checked runtime request.

Six controlled cycles restore all 43 context registers. Front and main
cameras each capture three buffers while GDC is off. The ten-minute RTC
cycle passes in 599.723 seconds. Timekeeping is suspended for 597.980
seconds. GDC is off after wake, and all context checks pass. The genpd
resume path powers it on once, then turns it off again. The first test
rejected that expected count change. The RTC and hardware checks pass.

Runtime 49 owns `pixel6a-power-setup.service`. It checks the installed
kernel, driver RPM, loaded module build note, and protection services
before it releases the unused reference. It restores a failed release.
An already-off domain needs no second request. Driver code and startup
policy stay in their RPMs. New userdata builds require runtime 49.

The signed driver build is
[11624209](https://copr.fedorainfracloud.org/coprs/build/11624209).
The runtime build is
[11624232](https://copr.fedorainfracloud.org/coprs/build/11624232).
Signed installation and normal startup pass. The service loads the
signed driver, verifies its build note, and leaves GDC off. A further
30.297-second RTC cycle passes with context restoration and GDC off
after wake. Both native cameras capture three buffers without a GDC
power transition. The signed-startup ten-minute repeat passes in
599.896 seconds, with timekeeping suspended for 598.469 seconds.
GDC is off after wake and its context matches. No service fails.
USB remains connected.
These tests give no battery power result.

The next power steps are a matched USB-free CPU/GDC measurement, checked
WLAN I/A resources and L1 substates, complete last-core cluster control,
and a clock-consumer audit. Keep `SuspendState=freeze`, protection,
modem registration, Wi-Fi D0 retention, and automatic suspend disabled.

## Earlier WLAN I/A source candidate

The active WLAN controller reports I/A missing, L0, and zero L1-enable
counts. Its capability offsets match the owned controller sequence.
Current link setup hides RC L1 support when the switch is off. This does
not prove that the physical controller lacks L1 support.

A local source candidate adds the public HSI2 I/A range at 0x14500000,
size 0x1000, and three GEN4A clocks with IDs 7, 8, and 30. The full
Bluejay Device Tree compiles. Resource names, clock IDs, and clock
counts pass. The candidate keeps the switch off and changes no modem
node. This early candidate was kept separate for RAM qualification.
The later WLAN section gives the completed tests and signed kernel 22
build. Do not change a bound platform resource or force ASPM from userspace.

## WLAN L1 power pair, 31 December 2026

The exact WLAN I/A RAM image and signed Wi-Fi 12 pass two USB-free
ten-minute RTC tests. Wi-Fi stays connected in both tests. Only WLAN L1
changes. Power 5 and runtime 53 keep all five unused domains off.

| WLAN L1 | Average current | Average power | Cycle time | Timekeeping suspended |
| --- | --- | --- | --- | --- |
| On | 119.9 mA | 0.486 W | 600.347 seconds | 598.770 seconds |
| Off | 192.1 mA | 0.772 W | 599.555 seconds | 598.045 seconds |

The measured saving is 72.2 mA / 0.286 W. Timer IRQ rates are 2.41 and
2.20 per second. Both RTC wakes, empty alarms, Wi-Fi returns, and all
five restored domain contexts pass. No checked kernel, Wi-Fi, UFS, or
PHY fault occurs. The modem stays registered with L1 disabled and zero
L1 sequence counts. No cellular traffic test is run.

These are single gauge samples. A 1 mAh step changes each ten-minute
estimate by about 6 mA. Temperature changes from 27.6 to 25.2 C in the
on arm and 25.5 to 24.7 C in the off arm. Repeat matched thirty-minute
tests before the final standby power claim. The remaining 0.486 W is
still high. Firmware CPU, cluster, MIF, and SoC residency checks are next.

Runtime 54 packages the WLAN-only setting before Wi-Fi firmware startup.
It checks I/A resources, clock names and IDs, the HSI2 provider, the running
kernel, and one pcie_aspm=off boot option. Missing prerequisites keep L1
off. Kernel 22 and Wi-Fi 12 are required. Five startup tests and all
existing runtime tests pass. The builder adds the tested boot option.
Signed runtime build [11633313](https://copr.fedorainfracloud.org/coprs/build/11633313)
passes. Host and device signatures pass. Kernel 22 and runtime 54 are
installed. The packaged helper, exact RAM image check, five domain
contexts, protection services, and modem policy pass. Normal signed
boot and automatic startup remain pending. Fresh userdata is building
through standard make build with kernel 22 and runtime 54.

## Fresh images, 31 December 2026

Standard rootless make build passes with kernel 22, runtime 54, Wi-Fi 12,
power 5, and camera 25. The 3 GiB userdata filesystem passes read-only
e2fsck. Its service presets and PARTLABEL=userdata fstab pass. All three
outputs belong to host UID/GID 1000. All image checksums pass. A repeated
make build skips all three outputs. The original images remain saved
for recovery. No userdata or vendor image is flashed in these tests.

The GitHub build for builder commit efa99fd also passes.
[Run 52962399993](https://github.com/BOPOHA/pixel6a-builder/actions/runs/52962399993)
builds all three images and runs its checksum checks. The earlier run
failed during COPR HTTP 503 downtime. The new run uses published runtime 54.

Kernel 22 and runtime 54 are installed on the phone. The packaged WLAN
helper and exact RAM image checks pass. Modem L1 stays off. Normal signed
boot and automatic startup still need Fastboot. The separate read-only
firmware diagnostic is ready for RAM boot after that physical step.
The remaining 0.486 W needs CPU, cluster, MIF, and SoC residency evidence
and longer matched power tests. No final standby power claim is made.
