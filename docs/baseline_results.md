# Baseline PAM4 Link Characterization

## 1. Objective

Establish the baseline performance of a 112 Gbps PAM4
communication link prior to introducing comparator
mismatch, adaptive threshold calibration, or equalization.

The baseline simulation evaluates transmitter functionality,
channel-induced distortion, additive noise, and receiver
decision accuracy.

## 2. Simulation Configuration

| Parameter | Value |
|---|---:|
| Data Rate | 112 Gbps |
| Modulation | Gray-coded PAM4 |
| Symbol Rate | 56 Gbaud |
| Unit Interval | 17.857 ps |
| Voltage Swing | 900 mV |
| Voltage Levels | 0, 300, 600, 900 mV |
| Decision Thresholds | 150, 450, 750 mV |
| Channel Model | First-order low-pass |
| Channel Cutoff Frequency | 20 GHz |
| Noise Standard Deviation | 30 mV |
| Sampling Phase | 0.90 UI |
| Samples per Symbol | 100 |
| Transmitted Bits | 100,000 |
| Transmitted Symbols | 50,000 |
| Random Seed | 42 |
| Simulation Environment | MATLAB R2023b |

## 3. Transmitter Verification

![PAM4 Transmitter](../../results/figures/Baseline/transmitter.png)

The transmitter generates four discrete voltage levels
using Gray-coded PAM4 modulation. Each symbol occupies
a duration of approximately 17.86 ps.

The ideal transmitter waveform assumes instantaneous
voltage transitions.

## 4. Channel Characterization

![Channel Characterization](../../results/figures/Baseline/channel_characterization.png)

The first-order low-pass channel introduces finite rise
and fall times, resulting in incomplete voltage settling
and intersymbol interference (ISI).

Consecutive symbols of identical voltage allow additional
settling time, while large voltage transitions exhibit
greater deviation from their intended voltage levels.

Additive white Gaussian noise (AWGN) is introduced
following channel filtering to model random voltage
disturbances at the receiver input.

## 5. Receiver Sampling

![Receiver Sampling](../../results/figures/Baseline/receiver_sampling.png)

The receiver samples the incoming waveform at 0.90 UI
using three fixed decision thresholds.

The comparator outputs form a thermometer code that is
decoded into the corresponding Gray-coded binary pair.

The initial sampling phase was selected to accommodate
channel settling. Sampling phase optimization remains
a subject of further investigation.

## 6. Baseline Performance

Two configurations were evaluated using the same
transmitted binary sequence.

| Metric | Ideal Link | Channel + AWGN |
|---|---:|---:|
| Transmitted Bits | 100,000 | 100,000 |
| Transmitted Symbols | 50,000 | 50,000 |
| Bit Errors | 0 | 774 |
| Symbol Errors | 0 | 774 |
| BER | 0 observed | 7.74e-3 |
| SER | 0 observed | 1.548e-2 |

## 7. Analysis

### Ideal Link Verification

The receiver recovered all 100,000 transmitted bits
under ideal channel conditions, verifying the baseline
modulation, sampling, and decoding functionality for
the tested sequence.

### Channel Impairments

The combined effects of bandwidth limitation and
additive noise produced an observed BER of 7.74e-3,
corresponding to a bit error percentage of 0.774%.

The resulting BER exceeds the preliminary objective
of 1e-4 by a factor of 77.4.

### Gray-Code Performance

The observed relationship between BER and SER was:

$$
BER = \frac{SER}{2}
$$

All 774 incorrectly detected symbols resulted in
exactly one bit error each. This is consistent with
the expected behavior of Gray-coded PAM4 under
predominantly adjacent-level detection errors.

### Statistical Limitations

The ideal link produced zero observed errors across
100,000 transmitted bits.

Assuming independent bit error trials, the approximate
one-sided 95% confidence upper bound is:

$$
BER_{upper} \approx \frac{3}{100000} = 3 \times 10^{-5}
$$

Additional simulation trials are required to characterize
performance across different random sequences and
operating conditions.

## 8. Further Investigation

- Independent characterization of channel loss and AWGN
- Eye diagram generation and analysis
- BER versus sampling phase
- BER versus channel bandwidth
- BER versus noise standard deviation
- Comparator mismatch sensitivity
- Adaptive threshold calibration effectiveness

## 9. Reproducibility

Execute [main.m](../../matlab/main.m) from the MATLAB
source directory using the parameters listed above.

The ideal link configuration bypasses channel filtering
and additive noise by passing the transmitted waveform
directly to the receiver.

The impaired link configuration passes the filtered
and noise-corrupted waveform to the receiver.

## Related Documentation

- [Design Decisions](../design_decisions.md)
- [Project Overview](../../README.md)
