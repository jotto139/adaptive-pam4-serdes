# Adaptive PAM4 SerDes Receiver Design and Characterization

**Jackson Otto | Mixed Signal IC Design & Verification**

![Status](https://img.shields.io/badge/Status-In%20Development-blue)
![MATLAB](https://img.shields.io/badge/MATLAB-Simulation-orange)
![Focus](https://img.shields.io/badge/Focus-Mixed--Signal%20IC%20Design-green)

## Overview

This project investigates adaptive decision-threshold calibration
for high-speed PAM4 SerDes receivers subject to channel impairments,
electrical noise, and manufacturing-induced comparator mismatch.

A behavioral communication system has been implemented
in MATLAB to evaluate receiver performance under
controlled channel impairments. Future development
will investigate adaptive threshold calibration,
transistor-level simulation, and digital hardware
verification.

## Current Results

The initial MATLAB behavioral model has been implemented
and evaluated under ideal and bandwidth-limited channel
conditions.

![PAM4 Eye Diagram Comparison](/results/figures/Baseline/eye_comparison.png)

### Baseline Receiver Performance

| Metric | Ideal Link | 20 GHz Channel + AWGN |
|---|---:|---:|
| Data Rate | 112 Gbps | 112 Gbps |
| Transmitted Bits | 100,000 | 100,000 |
| Bit Errors | 0 | 774 |
| BER | 0 observed | 7.74e-3 |
| SER | 0 observed | 1.548e-2 |

The initial characterization demonstrates the effects
of bandwidth limitations and additive noise on PAM4
eye opening and receiver performance.

Adaptive threshold calibration and comparator mismatch
characterization are the next development milestones.

[View Full Baseline Characterization](docs/baseline_results.md)

## Motivation

PAM4 signaling increases data throughput by encoding two bits per
symbol. However, the reduced separation between adjacent voltage
levels increases susceptibility to noise and receiver offset.

This project investigates whether adaptive calibration can improve
receiver reliability while reducing sensitivity to manufacturing
variations.

## Research Question

To what extent can adaptive decision-threshold calibration improve
bit error rate and simulated manufacturing yield in high-speed
PAM4 receivers?

## Design Objectives

- Develop a 112 Gbps behavioral PAM4 communication model.
- Compare NRZ and PAM4 signaling under equivalent channel conditions.
- Characterize the effects of noise, bandwidth limitations, and jitter.
- Investigate comparator mismatch through Monte Carlo simulation.
- Develop and evaluate adaptive threshold calibration algorithms.
- Implement and verify selected digital components in SystemVerilog.
- Characterize selected analog circuit blocks in CMOS.

## Proposed System Architecture

```mermaid
flowchart TD
    subgraph TX[Transmitter]
        A[Binary Data Generator] --> B[Serializer]
        B --> C[Gray-Coded PAM4 Encoder]
        C --> D[Transmitter DAC]
    end

    subgraph CH[Communication Channel]
        D --> E[Bandwidth-Limited Channel]
        E --> F[Noise and Timing Impairments]
    end

    subgraph RX[Receiver]
        F --> G[Equalizer]
        G --> H[Comparator Bank]
        H --> I[PAM4 Decoder]
        I --> J[Deserializer]
    end

    subgraph CAL[Calibration and Verification]
        J --> K[Bit Error Rate Analysis]
        K --> L[Adaptive Threshold Controller]
        L -.-> H
    end
```

The transmitter converts parallel binary data into a serialized
PAM4 waveform. The communication channel introduces bandwidth
limitations, noise, and timing impairments.

The receiver reconstructs the transmitted data using equalization
and amplitude-based decision thresholds. An adaptive calibration
controller adjusts receiver thresholds based on training sequence
performance.

## Preliminary Design Specifications

| Parameter | Target |
|---|---|
| Behavioral Data Rate | 112 Gbps |
| Modulation | Gray-coded PAM4 |
| Symbol Rate | 56 Gbaud |
| Unit Interval | 17.857 ps |
| Nominal Voltage Swing | 900 mV |
| Decision Thresholds | 150, 450, 750 mV |
| Initial Samples per Symbol | 100 |
| Initial Test Sequence | 100,000 bits |
| Analog Technology | 120 nm CMOS |

The behavioral data rate is independent of the maximum achievable
operating frequency of the transistor-level implementation.

## Development Roadmap

- [x] Define project scope and preliminary specifications
- [x] Develop MATLAB behavioral transmitter
- [x] Implement PAM4 receiver and decoder
- [x] Model channel bandwidth limitations and AWGN
- [x] Generate comparative eye diagrams
- [x] Establish baseline BER and SER performance
- [ ] Establish automated verification tests
- [ ] Characterize BER across operating conditions
- [ ] Implement adaptive threshold calibration
- [ ] Perform Monte Carlo analysis
- [ ] Develop SystemVerilog implementation
- [ ] Design transistor-level circuit components
- [ ] Complete technical documentation

## Planned Development Tools

| Tool | Application |
|---|---|
| MATLAB | Behavioral modeling and signal processing |
| SystemVerilog | Digital design and verification |
| Cadence Virtuoso | Analog integrated circuit design |
| Git | Version control |

## Engineering Documentation

- [Design Decisions and Engineering Rationale](docs/design_decisions.md)
