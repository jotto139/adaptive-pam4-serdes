# Design Decisions — Adaptive PAM4 SerDes

This document records the engineering decisions, assumptions,
tradeoffs, and verification methods guiding the development
of an adaptive PAM4 SerDes receiver.

## DD-001 — Selection of 112 Gbps PAM4 Architecture

**Status:** Selected

### Decision

Implement a single-lane, 112 Gbps PAM4 behavioral model
in MATLAB to investigate high-speed serial communication
and adaptive receiver design.

### Rationale

A 112 Gbps data rate was selected for its relevance to
high-speed semiconductor interconnects.

PAM4 encodes two bits per symbol, reducing the required
symbol rate by 50% compared with NRZ at an equivalent
bit rate.

| Parameter | NRZ | PAM4 |
|---|---:|---:|
| Data Rate | 112 Gbps | 112 Gbps |
| Bits per Symbol | 1 | 2 |
| Symbol Rate | 112 Gbaud | 56 Gbaud |
| Symbol Period | 8.93 ps | 17.86 ps |
| Nyquist Frequency | 56 GHz | 28 GHz |
| Decision Thresholds | 1 | 3 |

The increased symbol period allows additional time for
signal settling, while the reduced Nyquist frequency
relaxes channel bandwidth requirements.

### Tradeoffs

- Reduced vertical eye opening at equivalent voltage swing
- Increased sensitivity to noise and comparator mismatch
- Increased receiver complexity
- Greater importance of accurate decision threshold placement

### Verification Plan

- Verify bit-to-symbol conversion and symbol timing.
- Compare NRZ and PAM4 under equivalent channel conditions.
- Characterize the effects of channel bandwidth on eye
  opening and bit error rate (BER).

### Limitations

The initial behavioral model assumes ideal sampling timing.
Transistor-level performance, clock recovery, and physical
implementation constraints are reserved for future study.

## DD-002 — Gray-Coded PAM4 and Voltage Level Selection

**Status:** Selected

### Decision

Implement Gray-coded PAM4 modulation using a nominal
900 mV voltage swing with equally spaced voltage levels
and midpoint decision thresholds.

| Symbol | Voltage Level |
|---|---:|
| 00 | 0 mV |
| 01 | 300 mV |
| 11 | 600 mV |
| 10 | 900 mV |

Nominal receiver decision thresholds are established
at 150 mV, 450 mV, and 750 mV.

### Rationale

Gray coding ensures that adjacent symbols differ by
only one bit, reducing the number of bit errors
associated with adjacent-level detection errors
without changing the symbol error rate.

The selected voltage swing provides a 300 mV level
separation and an ideal noise margin of 150 mV.

Midpoint thresholds minimize symbol error probability
under the assumptions of equally probable symbols,
additive zero-mean Gaussian noise with equal variance,
and negligible intersymbol interference.

### Tradeoffs

- Increasing voltage swing improves noise immunity
  at the expense of capacitive switching energy and
  potentially longer transition times.
- Decreasing voltage swing reduces switching energy
  but increases sensitivity to noise and receiver
  offset.
- Fixed midpoint thresholds may become suboptimal
  under nonideal channel and receiver conditions.

### Verification Plan

- Verify all four symbol-to-voltage mappings.
- Verify receiver decisions at threshold boundaries.
- Compare Gray-coded and natural binary BER and SER.
- Characterize BER sensitivity to voltage swing.

### Limitations

The 900 mV voltage swing is a behavioral modeling
assumption. Physical transmitter feasibility and
supply voltage constraints require further evaluation.

## DD-003 — Channel Modeling and Noise Characterization

**Status:** Selected

### Decision

Model the communication channel using a first-order
low-pass transfer function with additive white Gaussian
noise (AWGN) introduced at the receiver input.

The channel transfer function is defined as:

$$
H(s) = \frac{1}{1+sRC}
$$

The corresponding cutoff frequency is:

$$
f_c = \frac{1}{2\pi RC}
$$

### Initial Parameters

| Parameter | Value |
|---|---:|
| Channel Cutoff Frequency | 20 GHz |
| Channel Time Constant | 7.96 ps |
| Nyquist Frequency | 28 GHz |
| Attenuation at Nyquist | 4.71 dB |
| Noise Mean | 0 mV |
| Noise Standard Deviation | 30 mV |
| Proposed Bandwidth Sweep | 10–60 GHz |

### Rationale

A first-order low-pass channel provides a computationally
efficient method of investigating bandwidth limitations,
signal settling, and intersymbol interference (ISI).

An initial cutoff frequency of 20 GHz was selected to
introduce controlled signal degradation below the
28 GHz Nyquist frequency.

AWGN provides a reproducible approximation of random
receiver noise and allows independent characterization
of noise sensitivity.

### Tradeoffs

- Reduced channel bandwidth increases ISI and decreases
  available voltage and timing margins.
- Increasing noise amplitude increases the probability
  of incorrect symbol detection.
- A simplified channel model reduces computational
  complexity while sacrificing physical accuracy.

### Verification Plan

- Verify simulated frequency and step responses against
  analytical calculations.
- Characterize BER with channel impairments disabled.
- Independently characterize bandwidth limitations
  and additive noise.
- Sweep channel bandwidth and noise amplitude.
- Evaluate eye opening and BER under combined impairments.

### Limitations

The initial channel model excludes transmission-line
reflections, impedance discontinuities, crosstalk,
frequency-dependent conductor and dielectric losses,
and timing jitter.

The selected channel bandwidth and noise amplitude
are controlled modeling assumptions pending validation
against physical channel and receiver data.

Equalization techniques such as CTLE and DFE are
reserved for future investigation.

## DD-004 — Comparator Mismatch and Input-Referred Offset

**Status:** Selected

### Decision

Model comparator mismatch using an independent,
input-referred offset voltage for each of the three
PAM4 receiver comparators.

The effective decision threshold is defined as:

$$
V_{ref,eff}=V_{ref,nom}+V_{OS}
$$

Positive offset increases the effective decision
threshold.

### Rationale

Manufacturing variations in transistor threshold
voltage, device geometry, carrier mobility, and oxide
thickness can introduce differential pair mismatch
and comparator input-referred offset.

These offsets alter the receiver decision boundaries,
reducing available voltage margins and potentially
increasing BER.

Random threshold voltage mismatch can be approximated
using Pelgrom's relationship:

$$
\sigma(\Delta V_{TH}) =
\frac{A_{VT}}{\sqrt{WL}}
$$

Increasing transistor area can improve matching at
the expense of additional parasitic capacitance and
silicon area.

### Modeling Approach

- Introduce deterministic comparator offsets to
  characterize individual threshold sensitivity.
- Model random comparator offsets using independent,
  zero-mean Gaussian distributions.
- Hold comparator offsets constant throughout each
  simulated receiver's training and evaluation.
- Randomize offsets between Monte Carlo trials.
- Treat offset standard deviation as a swept parameter.

### Tradeoffs

- Increasing transistor area reduces random mismatch
  but may adversely affect high-speed performance.
- Digitally controlled threshold calibration introduces
  additional circuit complexity and training overhead
  while potentially reducing sensitivity to mismatch.

### Verification Plan

- Verify receiver operation with zero comparator offset.
- Independently sweep each comparator offset.
- Characterize BER sensitivity to comparator mismatch.
- Perform Monte Carlo simulations across multiple
  offset distributions.
- Compare calibrated and uncalibrated receiver
  performance under identical conditions.

### Limitations

The initial model assumes independent, static
comparator offsets.

Temperature-dependent drift, correlated process
variation, supply sensitivity, and dynamic comparator
effects are reserved for future investigation.

Offset distributions remain behavioral assumptions
pending transistor-level characterization.

## DD-005 — Adaptive Threshold Calibration

**Status:** Selected

### Decision

Implement foreground calibration using a known training
sequence and an exhaustive sweep of digitally adjustable
comparator reference voltages.

Each comparator will be calibrated independently using
its binary output and the expected decision associated
with each transmitted training symbol.

### Initial Calibration Parameters

| Parameter | Value |
|---|---:|
| Adjustment Range | ±80 mV |
| Adjustment Resolution | 5 mV |
| Adjustment Settings | 33 |
| Minimum Digital Code Width | 6 bits |
| Adjustable Comparators | 3 |

### Calibration Algorithm

1. Generate a known training sequence containing all
   four PAM4 voltage levels.
2. Sweep the reference adjustment of each comparator
   across all available settings.
3. Compare observed comparator outputs against expected
   binary decisions for each training symbol.
4. Record classification errors for each setting.
5. Select the midpoint of the widest contiguous range
   of settings producing the minimum error count.
6. Verify threshold ordering and flag adjustments
   reaching the calibration limits.
7. Freeze the selected adjustments and evaluate
   performance using an independent data sequence.

### Rationale

An exhaustive sweep provides a straightforward and
reproducible calibration method without requiring
prior knowledge of comparator offsets.

The algorithm establishes a performance reference
for future investigation of faster calibration methods.

Digitally controlled reference voltages could be
implemented using digital-to-analog converters (DACs).

### Tradeoffs

- Increased adjustment resolution improves correction
  precision but increases hardware and calibration costs.
- Increased adjustment range accommodates larger offsets
  but requires additional digital settings at fixed
  resolution.
- Longer training sequences improve statistical
  reliability while increasing calibration time.

### Verification Plan

Compare three receiver configurations under identical
evaluation waveforms:

- Baseline receiver without comparator mismatch.
- Uncalibrated receiver with comparator mismatch.
- Calibrated receiver with identical comparator mismatch.

Record selected adjustments, residual comparator offsets,
training length, and evaluation BER.

### Limitations

The algorithm assumes static comparator mismatch during
training and evaluation.

Threshold calibration cannot fully compensate for
intersymbol interference or timing errors.

The selected adjustment range and resolution are
preliminary behavioral design parameters.

## DD-006 — Bit Error Rate and Statistical Verification

**Status:** Selected

### Decision

Use pre-forward error correction (pre-FEC) bit error
rate (BER) as the primary receiver performance metric.

Symbol error rate (SER), eye opening, and residual
comparator offset will serve as supplementary
performance metrics.

### Performance Metrics

Bit error rate is defined as:

$$
BER = \frac{N_{bit\ errors}}{N_{transmitted\ bits}}
$$

Symbol error rate is defined as:

$$
SER = \frac{N_{symbol\ errors}}{N_{transmitted\ symbols}}
$$

Calibration improvement is defined as:

$$
G_{cal} =
\frac{BER_{uncalibrated}}{BER_{calibrated}}
$$

### Initial Verification Parameters

| Parameter | Value |
|---|---:|
| Initial Evaluation Length | 100,000 bits |
| PAM4 Evaluation Symbols | 50,000 |
| Statistical Confidence Level | 95% |
| Initial BER Objective | 10^-4 |
| Initial Calibration Improvement Objective | 10x |

Performance objectives are preliminary and will be
evaluated under explicitly documented channel, noise,
and mismatch conditions.

### Rationale

Pre-FEC BER directly characterizes receiver performance
without introducing error correction mechanisms that
could obscure the effects of receiver impairments.

Independent training and evaluation sequences reduce
the likelihood of overfitting calibration parameters
to a specific data sequence.

### Statistical Confidence

For zero observed errors, the approximate one-sided
95% confidence upper bound under independent bit
error trials is:

$$
BER_{upper} \approx \frac{3}{N_{bits}}
$$

An error-free simulation of 100,000 bits therefore
provides an approximate upper bound of 3 x 10^-5.

Zero observed errors do not establish an error-free
communication system.

### Verification Plan

- Verify exact bit recovery under ideal conditions.
- Evaluate baseline, uncalibrated, and calibrated
  receiver configurations using identical evaluation
  waveforms.
- Maintain independent training and evaluation data.
- Record transmitted bit counts and observed errors.
- Repeat simulations using multiple random seeds.
- Characterize BER versus noise amplitude, channel
  bandwidth, and comparator mismatch.
- Generate eye diagrams to evaluate signal integrity.
- Increase simulation length where additional
  statistical confidence is required.

### Limitations

Finite simulation lengths restrict the minimum BER
that can be reliably characterized.

Correlated errors introduced by channel memory may
reduce the applicability of independent-trial
confidence estimates.

Calibration improvement ratios are undefined when
the calibrated receiver produces zero observed errors.
In these cases, error counts and statistical upper
bounds will be reported.
