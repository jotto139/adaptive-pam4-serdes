function [rxBits, rxSymbols, sampledSignal] = receiver( ...
    rxSignal, thresholds, samplesPerSymbol, samplePhase)

% RECEIVER Sample and decode Gray-coded PAM4 signals.
%
% Inputs:
%   rxSignal         - Received voltage waveform (V)
%   thresholds       - Comparator reference voltages (V)
%   samplesPerSymbol - Oversampling factor
%   samplePhase      - Sampling position within UI
%
% Outputs:
%   rxBits           - Recovered binary sequence
%   rxSymbols        - Detected symbol indices (0-3)
%   sampledSignal    - Sampled receiver input voltages

%% Input Validation

assert(numel(thresholds) == 3, ...
    'PAM4 requires three decision thresholds.');

assert(all(diff(thresholds) > 0), ...
    'Thresholds must be strictly increasing.');

assert(samplePhase >= 0 && samplePhase < 1, ...
    'Sample phase must be between 0 and 1 UI.');

%% Sample Received Waveform

sampleIndex = floor(samplePhase * samplesPerSymbol) + 1;

sampledSignal = rxSignal(sampleIndex:samplesPerSymbol:end);

%% Comparator Decisions

C1 = sampledSignal >= thresholds(1);
C2 = sampledSignal >= thresholds(2);
C3 = sampledSignal >= thresholds(3);

%% Determine PAM4 Symbol

rxSymbols = double(C1) + double(C2) + double(C3);

%% Gray-Code Decoding

grayDecode = [0 0;
              0 1;
              1 1;
              1 0];

bitPairs = grayDecode(rxSymbols + 1, :);

%% Reconstruct Binary Sequence

rxBits = reshape(bitPairs.', 1, []);

end